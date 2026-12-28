Class {
	#name : #GtSequenceDiagramTraceActivation,
	#superclass : #Object,
	#instVars : [
		'id',
		'parent',
		'receiver',
		'method',
		'children',
		'outcome',
		'result',
		'arguments',
		'callerContext',
		'resultCaptured'
	],
	#category : #'GToolkit-Extensions-Visualization'
}

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> addChild: anActivation [
	anActivation parent: self.
	^ children add: anActivation
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> arguments [
	^ arguments
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> arguments: aCollection [
	arguments := aCollection
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> callerContext [
	^ callerContext
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> callerContext: aContext [
	callerContext := aContext
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> children [
	^ children
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> children: aCollection [
	children := aCollection
]

{ #category : #'gt - extensions' }
GtSequenceDiagramTraceActivation >> gtCallContextFor: aView [
	<gtView>
	| aDetails |
	aDetails := aView details
			title: 'Call context';
			question: 'Where did the call originate, which method and receiver ran, and how did it end?';
			priority: 1;
			row: 'Invocation' value: [ self id ];
			row: 'Method' value: [ self method ];
			row: 'Receiver' value: [ self receiver ];
			yourself.
	self callerContext
		ifNotNil: [ :aContext | aDetails row: 'Caller context' value: [ aContext ] ].
	self parent
		ifNil: [ aDetails row: 'Recorded parent' value: [ 'Top-level recorded call' ] ]
		ifNotNil: [ :aParent | 
			aDetails
				row: 'Recorded parent'
				value: [ aParent ]
				text: [ :aCall | aCall id printString , ' · ' , aCall method gtDisplayString ] ].
	aDetails row: 'Outcome' value: [ self outcomeDescription ].
	self arguments
		ifNotNil: [ :someArguments | aDetails row: 'Captured arguments' value: [ someArguments ] ].
	self hasCapturedResult
		ifTrue: [ aDetails row: 'Captured result' value: [ self result ] ].
	^ aDetails
]

{ #category : #'gt - extensions' }
GtSequenceDiagramTraceActivation >> gtCallerSourceFor: aView [
	<gtView>
	self callerContext ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Caller source';
		question: 'Where in the caller was this call made?';
		priority: 0;
		object: [ self callerContext ];
		view: #gtSourceFor:
]

{ #category : #'gt-extensions' }
GtSequenceDiagramTraceActivation >> gtSourceCodeFor: aView [
	<gtView>
	self method ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Source code';
		question: 'What code did this recorded call execute?';
		priority: 2;
		object: [ self method ];
		view: #gtSourceCodeFor:
]

{ #category : #testing }
GtSequenceDiagramTraceActivation >> hasCapturedResult [
	^ resultCaptured ifNil: [ result isNotNil ]
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> id [
	^ id
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> id: anId [
	id := anId
]

{ #category : #initialization }
GtSequenceDiagramTraceActivation >> initialize [
	super initialize.
	children := OrderedCollection new.
	outcome := #entered
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> intermediaryContext [
	(parent isNil or: [ callerContext isNil ]) ifTrue: [ ^ nil ].
	callerContext receiver == parent receiver ifTrue: [ ^ nil ].
	^ callerContext
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> method [
	^ method
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> method: aMethod [
	method := aMethod
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> outcome [
	^ outcome
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> outcome: aSymbol [
	outcome := aSymbol
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> outcomeDescription [
	^ self outcome
		caseOf: {[ #returned ] -> [ 'Returned normally' ].
				[ #unwound ] -> [ 'Unwound before returning' ].
				[ #entered ] -> [ 'Entered' ]}
		otherwise: [ self outcome asString ]
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> parent [
	^ parent
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> parent: anActivation [
	parent := anActivation
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> receiver [
	^ receiver
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> receiver: anObject [
	receiver := anObject
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> result [
	^ result
]

{ #category : #accessing }
GtSequenceDiagramTraceActivation >> result: anObject [
	result := anObject.
	resultCaptured := true
]

{ #category : #recording }
GtSequenceDiagramTraceActivation >> writeSignalsOn: aStream [
	aStream nextPut: #enter -> self.
	self children do: [ :each | each writeSignalsOn: aStream ].
	self outcome == #returned ifTrue: [ aStream nextPut: #return -> self ].
	self outcome == #unwound ifTrue: [ aStream nextPut: #unwind -> self ]
]
