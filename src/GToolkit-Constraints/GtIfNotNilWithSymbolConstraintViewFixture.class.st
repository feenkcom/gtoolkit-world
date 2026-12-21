Class {
	#name : #GtIfNotNilWithSymbolConstraintViewFixture,
	#superclass : #GtIfNotNilWithSymbolConstraint,
	#instVars : [
		'correctionCount'
	],
	#category : #'GToolkit-Constraints-Examples'
}

{ #category : #correcting }
GtIfNotNilWithSymbolConstraintViewFixture >> correctIssues [
	correctionCount := self correctionCount + 1
]

{ #category : #accessing }
GtIfNotNilWithSymbolConstraintViewFixture >> correctionCount [
	^ correctionCount ifNil: [ 0 ]
]

{ #category : #accessing }
GtIfNotNilWithSymbolConstraintViewFixture >> issues [
	^ self correctionCount isZero ifTrue: [ #('Example issue') ] ifFalse: [ #() ]
]
