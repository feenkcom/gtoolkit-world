"
I compare two {{gtClass:GtPackageDependencyStatuses}} reports, typically of the same package analyzed at different times. For each depended-on package I answer a {{gtClass:GtPackageDependencyStatusChange}} that says whether the dependency was added, removed, changed or is unchanged.
"
Class {
	#name : #GtPackageDependencyStatusesComparison,
	#superclass : #Object,
	#instVars : [
		'before',
		'after'
	],
	#category : #'GToolkit-DependencyAnalyzer-Status'
}

{ #category : #'instance creation' }
GtPackageDependencyStatusesComparison class >> before: aBeforeStatuses after: anAfterStatuses [
	^ self new
		before: aBeforeStatuses;
		after: anAfterStatuses
]

{ #category : #accessing }
GtPackageDependencyStatusesComparison >> after [
	^ after
]

{ #category : #accessing }
GtPackageDependencyStatusesComparison >> after: aStatuses [
	after := aStatuses
]

{ #category : #accessing }
GtPackageDependencyStatusesComparison >> before [
	^ before
]

{ #category : #accessing }
GtPackageDependencyStatusesComparison >> before: aStatuses [
	before := aStatuses
]

{ #category : #comparing }
GtPackageDependencyStatusesComparison >> changes [
	| theBefore theAfter |
	theBefore := (before dependencies
			collect: [ :each | each dependencyPackageName -> each ]) asDictionary.
	theAfter := (after dependencies
			collect: [ :each | each dependencyPackageName -> each ]) asDictionary.
	^ (theBefore keys asSet
		addAll: theAfter keys;
		yourself) asSortedCollection asArray
		collect: [ :eachName | 
			GtPackageDependencyStatusChange
				packageName: eachName
				before: (theBefore at: eachName ifAbsent: [ nil ])
				after: (theAfter at: eachName ifAbsent: [ nil ]) ]
]

{ #category : #comparing }
GtPackageDependencyStatusesComparison >> differences [
	^ self changes reject: [ :each | each isUnchanged ]
]

{ #category : #views }
GtPackageDependencyStatusesComparison >> gtChangesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Changes';
		priority: 1;
		items: [ self changes ];
		column: 'Change'
			do: [ :aColumn | 
				aColumn
					width: 60;
					cellStencil: [ BlElement new
							layout: BlFrameLayout new;
							constraintsDo: [ :c | 
								c horizontal fitContent.
								c vertical fitContent ] ];
					dataBinder: [ :aCell :eachChange | 
						aCell
							removeChildren;
							addChild: (eachChange iconElementIn: aCell theme status) ] ];
		column: 'Package'
			text: [ :eachChange :aRowIndex :aColumnIndex :aTheme | 
				eachChange packageName asRopedText
					foreground: (eachChange kindBorderColorIn: aTheme status) ]
			weight: 0.5;
		column: 'Before'
			text: [ :eachChange :aRowIndex :aColumnIndex :aTheme | 
				eachChange beforeStatusLabel asRopedText
					foreground: (eachChange beforeColorIn: aTheme status) ]
			width: 200;
		column: 'After'
			text: [ :eachChange :aRowIndex :aColumnIndex :aTheme | 
				eachChange afterStatusLabel asRopedText
					foreground: (eachChange afterColorIn: aTheme status) ]
			width: 200;
		column: 'Dependencies'
			text: [ :eachChange :aRowIndex :aColumnIndex :aTheme | 
				eachChange amountsLabel asRopedText
					foreground: (eachChange kindBorderColorIn: aTheme status) ]
			width: 100
]

{ #category : #views }
GtPackageDependencyStatusesComparison >> gtFlowFor: aView [
	<gtView>
	| aShowsUnchanged |
	aShowsUnchanged := false.
	^ aView canvassable
		title: 'Flow';
		priority: 2;
		question: 'Which dependencies moved between status groups?';
		stencil: [ GtPackageDependencyStatusesComparisonFlowElement
				comparison: self
				showsUnchanged: aShowsUnchanged ];
		actionToggleDo: [ :aToggle | 
			aToggle
				label: 'Show unchanged';
				isActivated: false;
				activatedAction: [ :aButton :aTab | 
					aShowsUnchanged := true.
					aTab viewContentElement phlow update ];
				deactivatedAction: [ :aButton :aTab | 
					aShowsUnchanged := false.
					aTab viewContentElement phlow update ] ]
]

{ #category : #printing }
GtPackageDependencyStatusesComparison >> printOn: aStream [
	| theChanges |
	theChanges := self changes.
	aStream
		print: (theChanges select: [ :each | each isAdded ]) size;
		nextPutAll: ' added, ';
		print: (theChanges select: [ :each | each isRemoved ]) size;
		nextPutAll: ' removed, ';
		print: (theChanges select: [ :each | each isChanged ]) size;
		nextPutAll: ' changed'
]
