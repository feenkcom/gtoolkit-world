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

{ #category : #examples }
GtIfNotNilWithSymbolConstraintExamples >> fixAllUpdatesIssues [
	<gtExample>
	| constraint scripter |
	constraint := GtIfNotNilWithSymbolConstraintViewFixture new.
	scripter := BlScripter new element: (GtInspector createOn: constraint).
	scripter click
		// BrTab;
		@ [ :tab | tab label asString = 'Issues' ];
		play.
	scripter assert
		value: [ :list | list childrenCount ] equals: 1;
		// GtPhlowColumnedListId;
		/ #scrollable;
		play.
	scripter click
		// BrButton;
		@ [ :button | button label asString = 'Fix all' ];
		play.
	self assert: constraint correctionCount equals: 1.
	scripter assert
		value: [ :list | list childrenCount ] equals: 0;
		// GtPhlowColumnedListId;
		/ #scrollable;
		play.
	^ scripter
]

{ #category : #examples }
GtIfNotNilWithSymbolConstraintExamples >> issuesView [
	<gtExample>
	| constraint view |
	constraint := GtIfNotNilWithSymbolConstraintViewFixture new.
	view := constraint gtItemsFor: GtPhlowView empty.
	self assert: view title equals: 'Issues'.
	self assert: view columns size equals: 2.
	self assert: view actions size equals: 2.
	self assert: view actions last label equals: 'Fix all'.
	self assert: constraint correctionCount equals: 0.
	^ view
]
