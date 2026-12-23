"
Examples of {{gtClass:GtPackageDependencyStatusAnalyzer}} using the package {{gtPackage:GToolkit-Phlow}}.
"
Class {
	#name : #GtPackageDependencyStatusAnalyzerExamples,
	#superclass : #Object,
	#category : #'GToolkit-DependencyAnalyzer-Examples'
}

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> analyzerForPhlow [
	<gtExample>
	<return: #GtPackageDependencyStatusAnalyzer>
	| anAnalyzer |
	anAnalyzer := GtPackageDependencyStatusAnalyzer
			package: 'GToolkit-Phlow' asPackage.
	self assert: anAnalyzer package name equals: 'GToolkit-Phlow'.
	^ anAnalyzer
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> assertDependencyRuleSource: aSource contains: aDependencyName and: thePackages [
	self assert: (aSource includesSubstring: aDependencyName asString printString).
	self
		assert: (aSource lines
				count: [ :each | each includesSubstring: aDependencyName asString printString ])
		equals: 1.
	thePackages
		ifNotNil: [ :aCollection | 
			aCollection
				do: [ :eachPackage | self assert: (aSource includesSubstring: eachPackage name asString printString) ] ]
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> declaredDependencyRulesView [
	<gtExample>
	<return: #GtPhlowTreeView>
	| aReport aView theRules theExpectedNames anElement |
	aReport := self reportForPhlow.
	aView := aReport gtDeclaredDependencyRulesFor: GtPhlowView empty.
	self assert: aView title equals: 'Declared dependency rules'.
	theRules := aView itemsBuilder value.
	self
		assert: (theRules collect: #key)
		equals: {'Should depend on'.
				'Must not depend on'.
				'Must only depend on'}.
	theRules
		do: [ :eachRule | 
			theExpectedNames := (eachRule value ifNil: [ #() ]) collect: #name.
			self
				assert: ((aView childrenBuilder value: eachRule) collect: #name) asSet
				equals: theExpectedNames asSet ].
	anElement := aView asElement.
	self assert: anElement class equals: BrSimpleTree.
	^ aView
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> dependencyContextMenu [
	<gtExample>
	<return: #GtPhlowColumnedListView>
	| aReport aView aDependencyName theNames aSource |
	aReport := self reportForPhlow.
	aView := aReport gtDependenciesFor: GtPhlowView empty.
	self
		assert: (aView contextMenuActions collect: #label) asArray
		equals: {'Browse dependency status'.
				'Browse package'.
				'Set as should depend on'.
				'Set as must not depend on'}.
	aDependencyName := aReport dependencies first dependencyPackageName.
	theNames := (aReport package gtDeclaredShouldDependOn ifNil: [ #() ])
			collect: #name.
	theNames := (theNames copyWith: aDependencyName) copyWith: aDependencyName.
	aSource := aReport shouldDependOnSourceFor: theNames.
	self
		assertDependencyRuleSource: aSource
		contains: aDependencyName
		and: aReport package gtDeclaredShouldDependOn.
	theNames := (aReport package gtDeclaredMustNotDependOn ifNil: [ #() ])
			collect: #name.
	theNames := (theNames copyWith: aDependencyName) copyWith: aDependencyName.
	aSource := aReport mustNotDependOnSourceFor: theNames.
	self
		assertDependencyRuleSource: aSource
		contains: aDependencyName
		and: aReport package gtDeclaredMustNotDependOn.
	^ aView
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> infoView [
	<gtExample>
	<return: #GtPhlowDetailsView>
	| aReport aView |
	aReport := self reportForPhlow.
	aView := aReport gtInfoFor: GtPhlowView empty.
	self assert: aView class equals: GtPhlowDetailsView.
	self assert: aView title equals: 'Info'.
	self
		assert: (aView phlowDetailRows collect: [ :eachRow | eachRow name ]) asArray
		equals: #('Package' 'Baselines' 'Analyzed at' 'Dependencies' 'Problems' 'Should validate baseline' 'Declared rules').
	^ aView
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> packageViewForwardsToReport [
	<gtExample>
	<return: #GtPhlowForwarderView>
	| aView |
	aView := 'GToolkit-Phlow' asPackage gtDependencyTreeFor: GtPhlowView empty.
	self assert: aView class equals: GtPhlowForwarderView.
	self assert: aView title equals: 'Dependencies'.
	^ aView
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> refreshedReport [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport theNames |
	aReport := self reportForPhlow.
	theNames := aReport dependencies
			collect: [ :each | each dependencyPackageName ].
	aReport dependencies: #().
	aReport refresh.
	self
		assert: (aReport dependencies collect: [ :each | each dependencyPackageName ])
		equals: theNames.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> reportForPhlow [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport theExpectedNames theNames |
	aReport := self analyzerForPhlow analyze.
	theExpectedNames := (aReport package gtDependencies
			collect: [ :each | each toPackage name ]) asSet.
	theNames := aReport dependencies
			collect: [ :each | each dependencyPackageName ].
	self assert: aReport package equals: 'GToolkit-Phlow' asPackage.
	self assert: theNames asSet equals: theExpectedNames.
	self assert: theNames asArray equals: theNames asSortedCollection asArray.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> reportMatchesBaselineAnalyzer [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport theAnalyzerNames |
	aReport := self reportForPhlow.
	theAnalyzerNames := (GtDependencyAnalyzerEasy
			analyzePackageNamed: aReport package name) packageDependencies
			collect: [ :each | each package name ].
	self
		assert: (aReport dependencies collect: [ :each | each dependencyPackageName ]) asSet
		equals: theAnalyzerNames asSet.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> reportProblemsAndTimestamp [
	<gtExample>
	<noTest>
	<return: #GtPackageDependencyStatuses>
	| aReport aTime |
	aReport := self reportForPhlow.
	self assert: aReport analyzedAt isNotNil.
	self
		assert: (aReport problems collect: [ :each | each dependencyPackageName ]) asArray
		equals: #(#'System-Utilities').
	self assert: aReport declaredRules size equals: 3.
	aTime := aReport analyzedAt.
	(Delay forMilliseconds: 5) wait.
	aReport refresh.
	self assert: aReport analyzedAt > aTime.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> singleBaselineIsSpawnedDirectly [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport |
	aReport := self reportForPhlow.
	self assert: aReport packageBaselines size equals: 1.
	self assert: aReport baselinesToSpawn equals: aReport packageBaselines anyOne.
	self assert: aReport baselinesToSpawn isCollection not.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> validationButtonHiddenWhenAlreadyValidated [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport |
	aReport := self reportForPhlow.
	self assert: aReport shouldValidateBaseline.
	self assert: (aReport gtInfoFor: GtPhlowView empty) actions isEmpty.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusAnalyzerExamples >> validationButtonIsInInfoView [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport anInfoActions theDependenciesActions |
	aReport := GtPackageDependencyStatuses new
			package: 'Announcements-Core' asPackage;
			dependencies: #().
	self assert: aReport shouldValidateBaseline not.
	anInfoActions := (aReport gtInfoFor: GtPhlowView empty) actions.
	theDependenciesActions := (aReport gtDependenciesFor: GtPhlowView empty)
			actions.
	self assert: anInfoActions size equals: 1.
	self assert: anInfoActions first label equals: 'Include in baseline validation'.
	self
		assert: (theDependenciesActions
				noneSatisfy: [ :each | each label = 'Include in baseline validation' ]).
	^ aReport
]
