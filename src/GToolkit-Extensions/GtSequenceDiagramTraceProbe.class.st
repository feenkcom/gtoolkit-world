"
I wrap a compiled method for a trace builder. Create a link with #linkForMethod:builder: on my class, attach the link to the method AST with #link:, and send the link #uninstall when finished.

While my builder owns the active recording in the calling process, I report selected calls entering, returning, or unwinding to that builder. The wrapped method executes during ordinary calls and during recording.
"
Class {
	#name : #GtSequenceDiagramTraceProbe,
	#superclass : #Object,
	#instVars : [
		'originalMethod',
		'builder'
	],
	#category : #'GToolkit-Extensions-Visualization'
}

{ #category : #testing }
GtSequenceDiagramTraceProbe class >> canInstrument: aMethod [
	^ aMethod methodClass instanceSide ~~ GtSequenceDiagramTraceProbe
		and: [ aMethod hasMetaLinks not and: [ aMethod ast isPrimitive not ] ]
]

{ #category : #testing }
GtSequenceDiagramTraceProbe class >> isInstalledOn: aMethod [
	^ aMethod ast links anySatisfy: [ :link | link metaObject class == self ]
]

{ #category : #'instance creation' }
GtSequenceDiagramTraceProbe class >> linkForMethod: aMethod builder: aBuilder [
	(self canInstrument: aMethod)
		ifFalse: [ self error: 'This method cannot be wrapped by a sequence trace probe' ].
	^ MetaLink new
		metaObject: (self new
				originalMethod: aMethod;
				builder: aBuilder;
				yourself);
		selector: #invokeIn:receiver:arguments:;
		arguments: #(context receiver arguments);
		control: #instead;
		options: #(#+ optionCompileOnLinkInstallation);
		yourself
]

{ #category : #initialization }
GtSequenceDiagramTraceProbe >> builder: aBuilder [
	builder := aBuilder
]

{ #category : #invoking }
GtSequenceDiagramTraceProbe >> invokeIn: anExecutionContext receiver: aReceiver arguments: anArray [
	| recording trace activation result returned |
	recording := GtSequenceDiagramTraceScope value.
	(recording isNil or: [ recording key ~~ builder ])
		ifTrue: [ ^ originalMethod valueWithReceiver: aReceiver arguments: anArray ].
	trace := recording value.
	activation := GtSequenceDiagramTraceScope
			value: nil
			during: [ builder
					enterMethod: originalMethod
					receiver: aReceiver
					arguments: anArray
					callerContext: anExecutionContext sender
					in: trace ].
	activation
		ifNil: [ ^ originalMethod valueWithReceiver: aReceiver arguments: anArray ].
	returned := false.
	^ [ result := originalMethod valueWithReceiver: aReceiver arguments: anArray.
	returned := true.
	result ]
		ensure: [ GtSequenceDiagramTraceScope
				value: nil
				during: [ returned
						ifTrue: [ builder
								returnFrom: activation
								result: result
								in: trace ]
						ifFalse: [ builder unwindFrom: activation in: trace ] ] ]
]

{ #category : #initialization }
GtSequenceDiagramTraceProbe >> originalMethod: aMethod [
	originalMethod := aMethod
]
