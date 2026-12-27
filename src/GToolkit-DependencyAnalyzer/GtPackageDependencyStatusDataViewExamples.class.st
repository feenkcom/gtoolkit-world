"
Examples of the LLM data views of dependency statuses. They analyze the dummy GtDependencyExample-* packages, so they do not change when real GToolkit dependencies change.
"
Class {
	#name : #GtPackageDependencyStatusDataViewExamples,
	#superclass : #Object,
	#category : #'GToolkit-DependencyAnalyzer-Examples'
}

{ #category : #private }
GtPackageDependencyStatusDataViewExamples >> assertSerializable: anObject [
	self
		assert: (anObject llmDataViewsFor: GtLDataView new) serializeToLlmPrimiteData
				serializeForMCP isNotEmpty
]

{ #category : #examples }
GtPackageDependencyStatusDataViewExamples >> declaredRulesDataView [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport theRules |
	aReport := self reportWithProblems.
	theRules := (aReport gtLlmDeclaredRulesDataViewFor: GtLDataView new)
			llmJsonData at: 'declaredRules'.
	self
		assert: ((theRules at: 'mustOnlyDependOn') at: 'usedButNotListed')
		equals: #('GtDependencyExample-Forbidden' 'GtDependencyExample-Undeclared').
	self
		assert: ((theRules at: 'mustOnlyDependOn') at: 'listedButUnused')
		equals: #('GtDependencyExample-Unused').
	self
		assert: ((theRules at: 'mustNotDependOn') at: 'violated')
		equals: #('GtDependencyExample-Forbidden').
	self
		assert: ((theRules at: 'shouldDependOn') at: 'unused')
		equals: #('GtDependencyExample-Unused').
	self assertSerializable: aReport.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusDataViewExamples >> declaredRulesDataViewWithoutRules [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport |
	aReport := self reportWithoutProblems.
	self
		assert: (((aReport gtLlmDeclaredRulesDataViewFor: GtLDataView new) llmJsonData
				at: 'declaredRules') values allSatisfy: [ :each | each isNil ]).
	self assertSerializable: aReport.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusDataViewExamples >> dependenciesDataView [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport theRows |
	aReport := self reportWithProblems.
	theRows := (aReport gtLlmDependenciesDataViewFor: GtLDataView new) llmJsonData
			at: 'dependencies'.
	self
		assert: (theRows
				collect: [ :each | (each at: 'usageCounts') values inject: 0 into: [ :a :b | a + b ] ])
		equals: #(1 1 0 2 1).
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusDataViewExamples >> problemsDataView [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport theProblems |
	aReport := self reportWithProblems.
	theProblems := (aReport gtLlmProblemsDataViewFor: GtLDataView new) llmJsonData
			at: 'problems'.
	self
		assert: (theProblems collect: [ :each | each at: 'codeStatus' ])
		equals: #('mustNotDepend' 'shouldNotDepend' 'noLongerDepends').
	self
		assert: (theProblems first at: 'sampleUsages')
		equals: #('GtDependencyExampleSubject>>#newForbiddenObject -> GtDependencyExampleForbiddenObject').
	self assertSerializable: aReport.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusDataViewExamples >> problemsDataViewWithoutProblems [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport |
	aReport := self reportWithoutProblems.
	self
		assert: ((aReport gtLlmProblemsDataViewFor: GtLDataView new) llmJsonData at: 'problems')
				isEmpty.
	self assertSerializable: aReport.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusDataViewExamples >> reportWithProblems [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport |
	aReport := (GtPackageDependencyStatusAnalyzer
			package: 'GtDependencyExample-Subject' asPackage) analyze.
	self
		assert: (aReport dependencies
				collect: [ :each | each dependencyPackageName asString -> each codeStatusKey ])
				asArray
		equals: {'GtDependencyExample-Forbidden' -> 'mustNotDepend'.
				'GtDependencyExample-Undeclared' -> 'shouldNotDepend'.
				'GtDependencyExample-Unused' -> 'noLongerDepends'.
				'GtDependencyExample-Used' -> 'okay'.
				'Kernel' -> 'okay'}.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusDataViewExamples >> reportWithoutProblems [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport |
	aReport := (GtPackageDependencyStatusAnalyzer
			package: 'GtDependencyExample-Used' asPackage) analyze.
	self assert: aReport problems isEmpty.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusDataViewExamples >> summaryDataView [
	<gtExample>
	<return: #GtPackageDependencyStatuses>
	| aReport theData |
	aReport := self reportWithProblems.
	theData := (aReport gtLlmSummaryDataViewFor: GtLDataView new) llmJsonData.
	self assert: (theData at: 'package') equals: 'GtDependencyExample-Subject'.
	self assert: (theData at: 'dependencyCount') equals: 5.
	self assert: (theData at: 'problemCount') equals: 3.
	self assert: ((theData at: 'codeStatusCounts') at: 'okay') equals: 2.
	self assertSerializable: aReport.
	^ aReport
]

{ #category : #examples }
GtPackageDependencyStatusDataViewExamples >> usagesDataView [
	<gtExample>
	<return: #GtPackageDependencyStatus>
	| aStatus theData |
	aStatus := self reportWithProblems dependencies
			detect: [ :each | each dependencyPackageName = 'GtDependencyExample-Used' ].
	theData := (aStatus gtLlmUsagesDataViewFor: GtLDataView new) llmJsonData.
	self assert: (theData at: 'usageCount') equals: 2.
	self
		assert: ((theData at: 'targets') collect: [ :each | each at: 'target' ])
		equals: #('GtDependencyExampleUsedObject').
	self
		assert: ((theData at: 'targets') first at: 'inheritance')
		equals: #('GtDependencyExampleSubject').
	self assertSerializable: aStatus.
	^ aStatus
]

{ #category : #examples }
GtPackageDependencyStatusDataViewExamples >> usagesDataViewWithoutUsages [
	<gtExample>
	<return: #GtPackageDependencyStatus>
	| aStatus theData |
	aStatus := self reportWithProblems dependencies
			detect: [ :each | each dependencyPackageName = 'GtDependencyExample-Unused' ].
	theData := (aStatus gtLlmUsagesDataViewFor: GtLDataView new) llmJsonData.
	self assert: (theData at: 'usageCount') equals: 0.
	self assert: (theData at: 'targets') isEmpty.
	self assertSerializable: aStatus.
	^ aStatus
]
