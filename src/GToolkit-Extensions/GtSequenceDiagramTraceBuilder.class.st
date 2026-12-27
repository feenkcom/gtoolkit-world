"
I build a call tree while a block runs. Configure me with #classes: to select methods declared on the supplied behaviors. A class selects both sides, and a metaclass selects only its own methods. Use #methods: to select individual methods. Combining them selects their union.

#recordDuring: installs probes for the selected methods before running the block and uninstalls them as the recording exits. Installation skips primitives and methods that already have MetaLinks.

Capture runs in the calling process and folds intermediate untraced calls into the nearest recorded activation. Each returned call retains its result by default. Set #captureArguments: to true to retain arguments, or #captureResults: to false to omit call results. If the block unwinds, #lastTrace gives the partial trace.
"
Class {
	#name : #GtSequenceDiagramTraceBuilder,
	#superclass : #Object,
	#instVars : [
		'classes',
		'methodSelectorsByBehavior',
		'captureArguments',
		'captureResults',
		'lastTrace'
	],
	#category : #'GToolkit-Extensions-Visualization'
}

{ #category : #accessing }
GtSequenceDiagramTraceBuilder >> captureArguments: aBoolean [
	captureArguments := aBoolean
]

{ #category : #accessing }
GtSequenceDiagramTraceBuilder >> captureResults: aBoolean [
	captureResults := aBoolean
]

{ #category : #accessing }
GtSequenceDiagramTraceBuilder >> classes: aCollection [
	classes := aCollection asArray copy
]

{ #category : #recording }
GtSequenceDiagramTraceBuilder >> enterMethod: aMethod receiver: aReceiver arguments: anArray callerContext: aCallerContext in: aTrace [
	| activation |
	(self includesMethod: aMethod in: aTrace) ifFalse: [ ^ nil ].
	activation := GtSequenceDiagramTraceActivation new
			id: aTrace nextInvocationId;
			receiver: aReceiver;
			method: aMethod;
			callerContext: (aCallerContext
					ifNotNil: [ :each | 
						each copy
							sender: nil;
							yourself ]);
			yourself.
	aTrace captureArguments ifTrue: [ activation arguments: anArray copy ].
	aTrace currentActivation
		ifNil: [ aTrace addRoot: activation ]
		ifNotNil: [ :aParent | aParent addChild: activation ].
	aTrace currentActivation: activation.
	^ activation
]

{ #category : #private }
GtSequenceDiagramTraceBuilder >> includesMethod: aMethod in: aTrace [
	| selectors |
	selectors := aTrace selectedSelectorsByBehavior
			at: aMethod methodClass
			ifAbsent: [ ^ false ].
	^ selectors includes: aMethod selector
]

{ #category : #initialization }
GtSequenceDiagramTraceBuilder >> initialize [
	super initialize.
	classes := #().
	captureArguments := false.
	captureResults := true
]

{ #category : #accessing }
GtSequenceDiagramTraceBuilder >> lastTrace [
	^ lastTrace
]

{ #category : #accessing }
GtSequenceDiagramTraceBuilder >> methods: aCollection [
	methodSelectorsByBehavior := IdentityDictionary new.
	aCollection
		do: [ :aMethod | 
			(methodSelectorsByBehavior
				at: aMethod methodClass
				ifAbsentPut: [ IdentitySet new ]) add: aMethod selector ]
]

{ #category : #recording }
GtSequenceDiagramTraceBuilder >> recordDuring: aBlock [
	| selection trace links |
	selection := self selectedSelectorsByBehavior.
	trace := GtSequenceDiagramTrace new
			script: aBlock;
			selectedSelectorsByBehavior: selection
				captureArguments: captureArguments
				captureResults: captureResults;
			yourself.
	links := OrderedCollection new.
	[ selection
		keysAndValuesDo: [ :behavior :selectors | 
			selectors
				do: [ :selector | 
					| method link |
					method := behavior compiledMethodAt: selector ifAbsent: [ nil ].
					(method notNil and: [ GtSequenceDiagramTraceProbe canInstrument: method ])
						ifTrue: [ link := GtSequenceDiagramTraceProbe linkForMethod: method builder: self.
							links add: link.
							method ast link: link ] ] ].
	trace result: (GtSequenceDiagramTraceScope value: self -> trace during: aBlock).
	trace completed: true ]
		ensure: [ [ links reverseDo: #uninstall ]
				ensure: [ lastTrace := trace.
					trace finishRecording ] ].
	^ trace
]

{ #category : #recording }
GtSequenceDiagramTraceBuilder >> returnFrom: anActivation result: anObject in: aTrace [
	aTrace captureResults ifTrue: [ anActivation result: anObject ].
	anActivation outcome: #returned.
	aTrace currentActivation: anActivation parent
]

{ #category : #private }
GtSequenceDiagramTraceBuilder >> selectedSelectorsByBehavior [
	| selection |
	selection := self selectorsForClasses: classes.
	methodSelectorsByBehavior
		ifNotNil: [ methodSelectorsByBehavior
				keysAndValuesDo: [ :behavior :selectors | (selection at: behavior ifAbsentPut: [ IdentitySet new ]) addAll: selectors ] ].
	^ selection
]

{ #category : #private }
GtSequenceDiagramTraceBuilder >> selectorsForClasses: someClasses [
	| selection |
	selection := IdentityDictionary new.
	someClasses
		do: [ :behavior | 
			selection at: behavior put: behavior selectors asSet.
			behavior isMeta
				ifFalse: [ selection at: behavior classSide put: behavior classSide selectors asSet ] ].
	^ selection
]

{ #category : #recording }
GtSequenceDiagramTraceBuilder >> unwindFrom: anActivation in: aTrace [
	anActivation outcome: #unwound.
	aTrace currentActivation: anActivation parent
]
