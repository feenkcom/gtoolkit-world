"
I show the name GtIfNotNilWithSymbolConstraint gives the block argument when it corrects ifNotNil: #selector.
"
Class {
	#name : #GtIfNotNilWithSymbolConstraintExamples,
	#superclass : #Object,
	#category : #'GToolkit-Constraints-Examples'
}

{ #category : #examples }
GtIfNotNilWithSymbolConstraintExamples >> correctionVariableNameAvoidsATemporary [
	"The method has a temporary v: the block argument of the correction is v1"

	<gtExample>
	<return: #ByteString>
	| aName |
	aName := GtIfNotNilWithSymbolConstraint new
			correctionVariableNameFor: (RBParser parseMethod: 'foo | v | v := 3. ^ v printString ifNotNil: #size').
	self assert: aName equals: 'v1'.
	self
		assert: (GtIfNotNilWithSymbolConstraint new
				correctionVariableNameFor: (RBParser parseMethod: 'foo ^ 3 printString ifNotNil: #size'))
		equals: 'v'.
	^ aName
]
