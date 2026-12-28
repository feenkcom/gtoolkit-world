"
I contain the activation tree for one execution. My diagram and inspector views read that tree.

#signals derives the ordered entries, returns, and unwinds. Each entry is an association from an event phase to the corresponding activation.
"
Class {
	#name : #GtSequenceDiagramTrace,
	#superclass : #Object,
	#instVars : [
		'activations',
		'result',
		'completed',
		'diagram',
		'script',
		'selectedSelectorsByBehavior',
		'captureArguments',
		'captureResults',
		'currentActivation',
		'nextInvocationId'
	],
	#category : #'GToolkit-Extensions-Visualization'
}

{ #category : #accessing }
GtSequenceDiagramTrace >> activations [
	^ activations
]

{ #category : #accessing }
GtSequenceDiagramTrace >> activations: aCollection [
	activations := aCollection.
	diagram := nil
]

{ #category : #recording }
GtSequenceDiagramTrace >> addRoot: anActivation [
	activations addLast: anActivation.
	diagram := nil
]

{ #category : #diagram }
GtSequenceDiagramTrace >> buildDiagram [
	| aDiagram anActor someRoots participantsByReceiver participantOrder |
	aDiagram := GtSequenceDiagram new.
	someRoots := self roots.
	someRoots ifEmpty: [ ^ aDiagram ].
	anActor := GtSequenceDiagramActor new
			name: 'Execution';
			beTextOnly;
			yourself.
	self script ifNotNil: [ :aScript | anActor model: aScript ].
	participantsByReceiver := IdentityDictionary new.
	participantOrder := OrderedCollection with: anActor.
	aDiagram
		messages: (someRoots
				collect: [ :each | 
					self
						messageFor: each
						from: anActor
						participants: participantsByReceiver
						orderedIn: participantOrder ]) asArray;
		participants: participantOrder asArray.
	^ aDiagram
]

{ #category : #accessing }
GtSequenceDiagramTrace >> captureArguments [
	^ captureArguments
]

{ #category : #accessing }
GtSequenceDiagramTrace >> captureResults [
	^ captureResults
]

{ #category : #accessing }
GtSequenceDiagramTrace >> completed [
	^ completed
]

{ #category : #accessing }
GtSequenceDiagramTrace >> completed: aBoolean [
	completed := aBoolean
]

{ #category : #accessing }
GtSequenceDiagramTrace >> currentActivation [
	^ currentActivation
]

{ #category : #recording }
GtSequenceDiagramTrace >> currentActivation: anActivation [
	currentActivation := anActivation.
	diagram := nil
]

{ #category : #accessing }
GtSequenceDiagramTrace >> diagram [
	^ diagram ifNil: [ diagram := self buildDiagram ]
]

{ #category : #recording }
GtSequenceDiagramTrace >> finishRecording [
	selectedSelectorsByBehavior := nil.
	currentActivation := nil.
	activations := activations asArray.
	diagram := nil
]

{ #category : #'gt-extensions' }
GtSequenceDiagramTrace >> gtCallsFor: aView [
	<gtView>
	| receiverNames |
	receiverNames := IdentityDictionary new.
	^ aView columnedTree
		title: 'Calls';
		question: 'Which calls were nested, and how did each finish?';
		priority: 10;
		items: [ receiverNames removeAll.
			self diagram participants
				do: [ :aParticipant | 
					(aParticipant isKindOf: GtSequenceDiagramClassRole)
						ifTrue: [ receiverNames at: aParticipant model put: aParticipant name ] ].
			self roots ];
		children: #children;
		expandUpTo: 2;
		column: 'Method'
			text: [ :aCall | aCall method selector ]
			weight: 2;
		column: 'Receiver'
			text: [ :aCall | receiverNames at: aCall receiver ifAbsent: [ aCall receiver class name ] ]
			weight: 2;
		column: 'ID'
			text: #id
			width: 40;
		column: 'Outcome' text: #outcomeDescription;
		send: [ :aCall | aCall ]
]

{ #category : #'gt - extensions' }
GtSequenceDiagramTrace >> gtDiagramFor: aView [
	<gtView>
	^ aView forward
		title: 'Diagram';
		question: 'Which calls and returns did this execution record?';
		priority: 1;
		object: [ self diagram ];
		view: #gtLiveFor:
]

{ #category : #'gt-extensions' }
GtSequenceDiagramTrace >> gtScriptFor: aView [
	<gtView>
	(self script respondsTo: #gtSourceCodeFor:) ifFalse: [ ^ aView empty ].
	^ aView forward
		title: 'Script';
		question: 'Which block was recorded in this execution?';
		priority: 5;
		object: [ self script ];
		view: #gtSourceCodeFor:
]

{ #category : #'gt-extensions' }
GtSequenceDiagramTrace >> gtSignalsFor: aView [
	<gtView>
	| someSignals positions |
	someSignals := self signals.
	positions := IdentityDictionary new.
	someSignals withIndexDo: [ :each :index | positions at: each put: index ].
	^ aView columnedList
		title: 'Signals';
		question: 'In what order did the recorded calls enter, return, or unwind?';
		priority: 30;
		items: [ someSignals ];
		column: 'Order'
			textDo: [ :aColumn | 
				aColumn
					format: [ :each | positions at: each ];
					width: 55;
					sortBy: [ :first :second | (positions at: first) > (positions at: second) ] ];
		column: 'Event'
			text: #key
			width: 80;
		column: 'Call ID'
			text: [ :each | each value id ]
			width: 70;
		column: 'Parent call ID'
			text: [ :each | each value parent ifNil: [ '' ] ifNotNil: [ :aValue | aValue id ] ]
			width: 90;
		column: 'Method'
			text: [ :each | each value method ifNil: [ '' ] ifNotNil: [ :aValue | aValue printString ] ];
		send: #value
]

{ #category : #initialization }
GtSequenceDiagramTrace >> initialize [
	super initialize.
	activations := OrderedCollection new.
	nextInvocationId := 0.
	captureArguments := false.
	captureResults := false.
	completed := false
]

{ #category : #diagram }
GtSequenceDiagramTrace >> messageFor: anActivation from: aSender participants: participantsByReceiver orderedIn: participantOrder [
	| aReceiver aMessage someChildren |
	aReceiver := participantsByReceiver
			at: anActivation receiver
			ifAbsentPut: [ participantOrder
					add: (GtSequenceDiagramClassRole new
							instance: participantOrder size asString;
							classRole: anActivation receiver class name;
							model: anActivation receiver;
							yourself) ].
	aMessage := aSender == aReceiver
			ifTrue: [ GtSequenceDiagramSelfMessage new
					participant: aReceiver;
					yourself ]
			ifFalse: [ GtSequenceDiagramSendMessage new
					sender: aSender;
					receiver: aReceiver;
					yourself ].
	someChildren := anActivation children
			collect: [ :each | 
				self
					messageFor: each
					from: aReceiver
					participants: participantsByReceiver
					orderedIn: participantOrder ].
	(anActivation outcome == #returned and: [ aSender ~~ aReceiver ])
		ifTrue: [ someChildren
				add: (GtSequenceDiagramResponseMessage new
						sender: aReceiver;
						receiver: aSender;
						model: anActivation;
						yourself) ].
	aMessage
		name: anActivation method selector asString;
		model: anActivation;
		intermediary: anActivation intermediaryContext;
		messages: someChildren asArray.
	^ aMessage
]

{ #category : #recording }
GtSequenceDiagramTrace >> nextInvocationId [
	nextInvocationId := nextInvocationId + 1.
	^ nextInvocationId
]

{ #category : #accessing }
GtSequenceDiagramTrace >> result [
	^ result
]

{ #category : #accessing }
GtSequenceDiagramTrace >> result: anObject [
	result := anObject
]

{ #category : #accessing }
GtSequenceDiagramTrace >> roots [
	^ self activations select: [ :each | each parent isNil ]
]

{ #category : #accessing }
GtSequenceDiagramTrace >> script [
	^ script
]

{ #category : #accessing }
GtSequenceDiagramTrace >> script: aBlock [
	script := aBlock.
	diagram := nil
]

{ #category : #accessing }
GtSequenceDiagramTrace >> selectedSelectorsByBehavior [
	^ selectedSelectorsByBehavior
]

{ #category : #recording }
GtSequenceDiagramTrace >> selectedSelectorsByBehavior: aDictionary captureArguments: aBoolean captureResults: anotherBoolean [
	selectedSelectorsByBehavior := aDictionary.
	captureArguments := aBoolean.
	captureResults := anotherBoolean
]

{ #category : #accessing }
GtSequenceDiagramTrace >> signals [
	^ Array
		streamContents: [ :aStream | self roots do: [ :each | each writeSignalsOn: aStream ] ]
]
