Class {
	#name : #GtSequenceDiagramTraceFixture,
	#superclass : #Object,
	#category : #'GToolkit-Extensions-Visualization'
}

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture class >> classAnswer [
	^ 41
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> answer [
	^ 40
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> countdown: aNumber [
	aNumber = 0
		ifTrue: [ self identity.
			^ 0 ].
	^ (self countdown: aNumber - 1) + 1
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> escapeThrough: aPartner [
	aPartner evaluate: [ ^ #escaped ].
	^ #unreachable
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> evaluate: aBlock [
	^ aBlock value
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> fails [
	self error: 'Trace fixture failure'
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> identity [
	0
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> manualAnswer [
	^ 42
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> recoverWith: aPartner [
	[ aPartner fails ] on: Error do: [ :anError | anError return ].
	^ aPartner answer
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> requestAnswerFrom: aCallee through: aRelay [
	^ aRelay answerFrom: aCallee
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> sendAnswerTo: aPartner [
	^ aPartner answer
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> startWith: aPartner [
	^ aPartner countdown: 2
]

{ #category : #'tracing examples' }
GtSequenceDiagramTraceFixture >> throughUnannotatedSend: aPartner [
	^ self sendAnswerTo: aPartner
]
