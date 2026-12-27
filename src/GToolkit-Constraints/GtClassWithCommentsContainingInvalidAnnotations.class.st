"
I check that the class comments of GT's packages hold no annotation that their Comment view cannot show as meant: a malformed annotation or one left open, a link to a method that is not an example, or an example preview that its result does not have (see {{gtClass:LePageValidatorInvalidAnnotationsResult}}).

An annotation that names missing code is reported by {{gtClass:GtClassWithCommentsContainingMissingReferences}}.
"
Class {
	#name : #GtClassWithCommentsContainingInvalidAnnotations,
	#superclass : #GtPharoConstraint,
	#traits : 'TLeInvalidCommentsConstraint',
	#classTraits : 'TLeInvalidCommentsConstraint classTrait',
	#category : #'GToolkit-Constraints'
}

{ #category : #accessing }
GtClassWithCommentsContainingInvalidAnnotations >> description [
	^ 'Class comments should hold only annotations that their Comment view can show: well-formed and closed, linking examples to methods that are examples, and showing previews that the example''s result has.'
]

{ #category : #accessing }
GtClassWithCommentsContainingInvalidAnnotations >> issues [
	| results |
	results := OrderedCollection new.
	self
		classCommentPagesDo: [ :aPage | 
			| invalidAnnotations |
			invalidAnnotations := LeInvalidAnnotationsModelVisitor new
					invalidAnnotationsInPage: aPage.
			invalidAnnotations isNotEmpty ifTrue: [ results add: invalidAnnotations ] ].
	^ results
]

{ #category : #accessing }
GtClassWithCommentsContainingInvalidAnnotations >> name [
	^ 'Classes with comments containing invalid annotations'
]

{ #category : #accessing }
GtClassWithCommentsContainingInvalidAnnotations >> packagesToAnalyse [
	^ BaselineOfGToolkit gtRlAllValidRPackages
]
