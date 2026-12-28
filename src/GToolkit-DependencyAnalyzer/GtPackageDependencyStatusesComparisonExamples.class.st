"
Examples of {{gtClass:GtPackageDependencyStatusesComparison}} comparing reports of {{gtPackage:GToolkit-Phlow}} dependencies.
"
Class {
	#name : #GtPackageDependencyStatusesComparisonExamples,
	#superclass : #Object,
	#category : #'GToolkit-DependencyAnalyzer-Examples'
}

{ #category : #examples }
GtPackageDependencyStatusesComparisonExamples >> changeColorsFollowTheTheme [
	<gtExample>
	<noTest>
	<return: #GtPackageDependencyStatusChange>
	| theChanges aStatusTheme anAdded aRemoved aChanged anUnchanged |
	theChanges := self comparisonWithAddedRemovedAndChanged changes.
	aStatusTheme := BlElement new theme status.
	anAdded := theChanges detect: [ :each | each isAdded ].
	aRemoved := theChanges detect: [ :each | each isRemoved ].
	aChanged := theChanges detect: [ :each | each isChanged ].
	anUnchanged := theChanges detect: [ :each | each isUnchanged ].
	self
		assert: (anAdded kindBackgroundColorIn: aStatusTheme)
		equals: aStatusTheme successBackgroundColor.
	self
		assert: (aRemoved kindBackgroundColorIn: aStatusTheme)
		equals: aStatusTheme errorBackgroundColor.
	self
		assert: (aChanged kindBackgroundColorIn: aStatusTheme)
		equals: aStatusTheme changesBackgroundColor.
	self
		assert: (anUnchanged kindBackgroundColorIn: aStatusTheme)
		equals: aStatusTheme neutralBackgroundColor.
	self
		assert: (anAdded kindBorderColorIn: aStatusTheme)
		equals: aStatusTheme successBorderColor.
	self
		assert: (aRemoved kindBorderColorIn: aStatusTheme)
		equals: aStatusTheme errorBorderColor.
	self
		assert: (aChanged kindBorderColorIn: aStatusTheme)
		equals: aStatusTheme failureBorderColor.
	self
		assert: (anUnchanged kindBorderColorIn: aStatusTheme)
		equals: aStatusTheme neutralBorderColor.
	^ anAdded
]

{ #category : #examples }
GtPackageDependencyStatusesComparisonExamples >> changeIcons [
	<gtExample>
	<noTest>
	<return: #Array>
	| theChanges theStatusTheme theIcons |
	theChanges := self comparisonWithAddedRemovedAndChanged changes.
	theStatusTheme := BlElement new theme status.
	theIcons := #(isAdded isRemoved isChanged isUnchanged)
			collect: [ :eachTest | 
				(theChanges detect: [ :each | each perform: eachTest ])
					iconElementIn: theStatusTheme ].
	self assert: (theIcons allSatisfy: [ :each | each isKindOf: BlElement ]).
	self
		assert: theIcons first background paint color
		equals: theStatusTheme successBorderColor.
	self
		assert: theIcons second background paint color
		equals: theStatusTheme errorBorderColor.
	self
		assert: theIcons third border paint color
		equals: theStatusTheme failureBorderColor.
	^ theIcons
]

{ #category : #examples }
GtPackageDependencyStatusesComparisonExamples >> changesView [
	<gtExample>
	<noTest>
	<return: #GtPhlowColumnedListView>
	| aView |
	aView := self comparisonWithAddedRemovedAndChanged
			gtChangesFor: GtPhlowView empty.
	self assert: aView title equals: 'Changes'.
	self
		assert: (aView columns collect: [ :each | each title ]) asArray
		equals: #('Change' 'Package' 'Before' 'After' 'Dependencies').
	^ aView
]

{ #category : #examples }
GtPackageDependencyStatusesComparisonExamples >> comparisonWithAddedRemovedAndChanged [
	<gtExample>
	<noTest>
	<return: #GtPackageDependencyStatusesComparison>
	| aBefore anAfter theAfterStatuses aChangedStatus aComparison |
	aBefore := 'GToolkit-Phlow' asPackage gtDependenciesStatusByAnalyzer.
	anAfter := 'GToolkit-Phlow' asPackage gtDependenciesStatusByAnalyzer.
	theAfterStatuses := (anAfter dependencies
			reject: [ :each | each dependencyPackageName = #'System-Utilities' ])
			asOrderedCollection.
	aChangedStatus := theAfterStatuses
			detect: [ :each | each dependencyPackageName = #Kernel ].
	aChangedStatus codeMustNotDepend.
	theAfterStatuses
		add: (GtPackageDependencyStatus new
				package: anAfter package;
				dependencyPackage: 'Collections-Abstract' asPackage;
				dependencies: #()).
	anAfter dependencies: theAfterStatuses asArray.
	aComparison := GtPackageDependencyStatusesComparison
			before: aBefore
			after: anAfter.
	self
		assert: (aComparison differences collect: [ :each | each packageName -> each kindLabel ])
				asArray
		equals: {#'Collections-Abstract' -> 'Added'.
				#Kernel -> 'Changed'.
				#'System-Utilities' -> 'Removed'}.
	^ aComparison
]

{ #category : #examples }
GtPackageDependencyStatusesComparisonExamples >> flowElement [
	<gtExample>
	<noTest>
	<return: #GtPackageDependencyStatusesComparisonFlowElement>
	| aFlow |
	aFlow := GtPackageDependencyStatusesComparisonFlowElement
			comparison: self comparisonWithAddedRemovedAndChanged
			showsUnchanged: true.
	self assert: (aFlow layout isKindOf: BlGridLayout).
	self assert: (aFlow children at: 1) text asString equals: 'Before'.
	self assert: (aFlow children at: 5) text asString equals: 'After'.
	self
		assert: (aFlow children select: [ :each | each isKindOf: BlParabollaArcElement ]) size
		equals: 31.
	self
		assert: (aFlow children select: [ :each | each geometry isKindOf: BlCircleGeometry ])
				size
		equals: 64.
	^ aFlow
]

{ #category : #examples }
GtPackageDependencyStatusesComparisonExamples >> flowElementOfIdenticalReportsWithoutUnchanged [
	<gtExample>
	<noTest>
	<return: #GtPackageDependencyStatusesComparisonFlowElement>
	| aFlow |
	aFlow := GtPackageDependencyStatusesComparisonFlowElement
			comparison: self identicalReports
			showsUnchanged: false.
	self
		assert: (aFlow children select: [ :each | each geometry isKindOf: BlCircleGeometry ])
				isEmpty.
	^ aFlow
]

{ #category : #examples }
GtPackageDependencyStatusesComparisonExamples >> flowElementWithoutUnchanged [
	<gtExample>
	<noTest>
	<return: #GtPackageDependencyStatusesComparisonFlowElement>
	| aFlow |
	aFlow := GtPackageDependencyStatusesComparisonFlowElement
			comparison: self comparisonWithAddedRemovedAndChanged
			showsUnchanged: false.
	self
		assert: (aFlow children select: [ :each | each isKindOf: BlParabollaArcElement ]) size
		equals: 1.
	self
		assert: (aFlow children select: [ :each | each geometry isKindOf: BlCircleGeometry ])
				size
		equals: 4.
	^ aFlow
]

{ #category : #examples }
GtPackageDependencyStatusesComparisonExamples >> flowViewHasUnchangedToggle [
	<gtExample>
	<noTest>
	<return: #GtPhlowCanvassableView>
	| aView theLabels |
	aView := self comparisonWithAddedRemovedAndChanged gtFlowFor: GtPhlowView empty.
	theLabels := aView actions
			collect: [ :each | 
				(each asElement: [ :anElement | anElement ] withHostElement: BlElement new)
					label asString ].
	self assert: (theLabels includes: 'Show unchanged').
	^ aView
]

{ #category : #examples }
GtPackageDependencyStatusesComparisonExamples >> identicalReports [
	<gtExample>
	<noTest>
	<return: #GtPackageDependencyStatusesComparison>
	| aComparison |
	aComparison := GtPackageDependencyStatusesComparison
			before: 'GToolkit-Phlow' asPackage gtDependenciesStatusByAnalyzer
			after: 'GToolkit-Phlow' asPackage gtDependenciesStatusByAnalyzer.
	self assert: aComparison changes size equals: 32.
	self assert: aComparison differences isEmpty.
	self
		assert: (aComparison changes allSatisfy: [ :each | each kindLabel = 'Unchanged' ]).
	^ aComparison
]

{ #category : #examples }
GtPackageDependencyStatusesComparisonExamples >> sameCountDifferentUsagesAreChanged [
	<gtExample>
	| firstUsage secondUsage firstStatus secondStatus change |
	firstUsage := GtPharoClassReference new
			referencingMethod: 'A>>#one';
			referencedClass: Object;
			yourself.
	secondUsage := GtPharoClassReference new
			referencingMethod: 'A>>#two';
			referencedClass: Object;
			yourself.
	firstStatus := GtPackageDependencyStatus new
			package: 'Gt4LlmCore' asPackage;
			dependencyPackage: 'Kernel' asPackage;
			dependencies: {firstUsage}.
	secondStatus := GtPackageDependencyStatus new
			package: 'Gt4LlmCore' asPackage;
			dependencyPackage: 'Kernel' asPackage;
			dependencies: {secondUsage}.
	change := GtPackageDependencyStatusChange
			packageName: #Kernel
			before: firstStatus
			after: secondStatus.
	self assert: change isChanged.
	^ change
]
