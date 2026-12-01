Class {
	#name : #GtByteArrayFigureViewExamples,
	#superclass : #Object,
	#category : #'GToolkit-Extensions-Examples'
}

{ #category : #examples }
GtByteArrayFigureViewExamples >> compiledBlockHasNoFigureView [
	<gtExample>
	<return: #GtPhlowEmptyView>
	| aView |
	aView := [ 42 ] compiledBlock gtFigureFor: GtPhlowView empty.
	self assert: aView class equals: GtPhlowEmptyView.
	^ aView
]

{ #category : #examples }
GtByteArrayFigureViewExamples >> compiledMethodHasNoFigureView [
	<gtExample>
	<return: #GtPhlowEmptyView>
	| aView |
	aView := (Object >> #printString) gtFigureFor: GtPhlowView empty.
	self assert: aView class equals: GtPhlowEmptyView.
	^ aView
]

{ #category : #examples }
GtByteArrayFigureViewExamples >> pngBytesHaveFigureView [
	<gtExample>
	<return: #GtPhlowExplicitView>
	| aView |
	aView := (ByteArray
			streamContents: [ :aStream | PNGReadWriter putForm: (Form extent: 2 @ 2 depth: 32) onStream: aStream ])
			gtFigureFor: GtPhlowView empty.
	self assert: aView title asString equals: 'Figure'.
	^ aView
]
