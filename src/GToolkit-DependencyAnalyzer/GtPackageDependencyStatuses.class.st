Class {
	#name : #GtPackageDependencyStatuses,
	#superclass : #Object,
	#instVars : [
		'package',
		'dependencies',
		'packageBaselines',
		'analyzedAt'
	],
	#category : #'GToolkit-DependencyAnalyzer-Status'
}

{ #category : #accessing }
GtPackageDependencyStatuses >> analyzedAt [
	^ analyzedAt
]

{ #category : #accessing }
GtPackageDependencyStatuses >> baselineStatusCounts [
	| theCounts |
	theCounts := Dictionary new.
	dependencies
		do: [ :eachStatus | 
			eachStatus baselineStatuses
				ifEmpty: [ theCounts
						at: 'undefined'
						update: [ :aCount | aCount + 1 ]
						initial: [ 1 ] ]
				ifNotEmpty: [ :theStatuses | 
					theStatuses
						do: [ :each | 
							theCounts
								at: each statusKey
								update: [ :aCount | aCount + 1 ]
								initial: [ 1 ] ] ] ].
	^ theCounts
]

{ #category : #accessing }
GtPackageDependencyStatuses >> baselinesToSpawn [
	^ packageBaselines size = 1
		ifTrue: [ packageBaselines anyOne ]
		ifFalse: [ packageBaselines ]
]

{ #category : #accessing }
GtPackageDependencyStatuses >> codeStatusCounts [
	| theCounts |
	theCounts := Dictionary new.
	dependencies
		do: [ :each | 
			theCounts
				at: each codeStatusKey
				update: [ :aCount | aCount + 1 ]
				initial: [ 1 ] ].
	^ theCounts
]

{ #category : #actions }
GtPackageDependencyStatuses >> compileMustOnlyDependOnMethod [
	^ package packageManifest class
		compile: self mustOnlyDependOnSource
		classified: 'dependencies'
]

{ #category : #accessing }
GtPackageDependencyStatuses >> declaredMustOnlyDependOnSource [
	"Answer the source of the currently declared rule in the manifest, or an empty string when there is none."

	| aManifest |
	aManifest := package packageManifestOrNil.
	^ aManifest
		ifNil: [ '' ]
		ifNotNil: [ :aManifestClass | 
			[ self mustOnlyDependOnSourceFor: aManifestClass mustOnlyDependOn ]
				onDNU: #mustOnlyDependOn
				do: [ :ex | '' ] ]
]

{ #category : #accessing }
GtPackageDependencyStatuses >> declaredRules [
	"Answer associations from a rule name to the declared package names, or nil when the rule is not declared."

	^ {'must not depend on' -> package gtDeclaredMustNotDependOn.
		'should depend on' -> package gtDeclaredShouldDependOn.
		'must only depend on' -> package gtDeclaredMustOnlyDependOn}
		collect: [ :each | 
			each key
				-> (each value
						ifNotNil: [ :thePackages | thePackages collect: [ :eachPackage | eachPackage name ] ]) ]
]

{ #category : #accessing }
GtPackageDependencyStatuses >> declaredRulesComparison [
	"Answer for each rule the declared package names and how they differ from the used ones, or nil when the rule is not declared."

	| theUsedNames theComparison |
	theUsedNames := self usedPackageNames.
	theComparison := [ :aCollectionOfPackages :aBlock | 
		aCollectionOfPackages
			ifNotNil: [ | theNames theEntry |
				theNames := (aCollectionOfPackages collect: [ :each | each name asString ])
						asSet.
				theEntry := Dictionary new.
				theEntry at: 'declared' put: theNames asArray sorted.
				aBlock value: theEntry value: theNames.
				theEntry ] ].
	^ {'mustOnlyDependOn'
			-> (theComparison
					value: package gtDeclaredMustOnlyDependOn
					value: [ :anEntry :theNames | 
						anEntry
							at: 'usedButNotListed'
							put: (theUsedNames copyWithoutAll: theNames) asArray sorted.
						anEntry
							at: 'listedButUnused'
							put: (theNames copyWithoutAll: theUsedNames) asArray sorted ]).
		'mustNotDependOn'
			-> (theComparison
					value: package gtDeclaredMustNotDependOn
					value: [ :anEntry :theNames | 
						anEntry
							at: 'violated'
							put: (theNames select: [ :each | theUsedNames includes: each ]) asArray sorted ]).
		'shouldDependOn'
			-> (theComparison
					value: package gtDeclaredShouldDependOn
					value: [ :anEntry :theNames | anEntry at: 'unused' put: (theNames copyWithoutAll: theUsedNames) asArray sorted ])}
		asDictionary
]

{ #category : #accessing }
GtPackageDependencyStatuses >> dependencies [

	^ dependencies
]

{ #category : #accessing }
GtPackageDependencyStatuses >> dependencies: aCollectionOfStatuses [
	dependencies := aCollectionOfStatuses.
	analyzedAt := DateAndTime now
]

{ #category : #'gt - views' }
GtPackageDependencyStatuses >> gtDeclaredDependencyRulesFor: aView [
	<gtView>
	^ aView tree
		title: 'Declared dependency rules';
		priority: 3;
		items: [ {'Should depend on' -> package gtDeclaredShouldDependOn.
				'Must not depend on' -> package gtDeclaredMustNotDependOn.
				'Must only depend on' -> package gtDeclaredMustOnlyDependOn} ];
		children: [ :each | 
			each isAssociation
				ifTrue: [ each value
						ifNil: [ #() ]
						ifNotNil: [ :thePackages | thePackages asSortedCollection: [ :a :b | a name < b name ] ] ]
				ifFalse: [ #() ] ];
		itemText: [ :each | 
			each isAssociation
				ifTrue: [ each value
						ifNil: [ each key , ' (not declared)' ]
						ifNotNil: [ :thePackages | each key , ' (' , thePackages size asString , ')' ] ]
				ifFalse: [ each name ] ];
		send: [ :each | each isAssociation ifTrue: [ package packageManifestOrNil ] ifFalse: [ each ] ]
]

{ #category : #'gt - extensions' }
GtPackageDependencyStatuses >> gtDependenciesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Dependencies';
		priority: 2;
		items: [ dependencies ];
		column: 'Package'
			text: [ :eachDependencyStatus | 
				eachDependencyStatus dependencyPackageName asRopedText
					foreground: eachDependencyStatus statusColor ]
			weight: 0.5;
		column: 'Baseline'
			text: [ :eachDependencyStatus | eachDependencyStatus baselineStatusLabel asRopedText ];
		column: 'Dependencies'
			text: [ :eachDependencyStatus | 
				eachDependencyStatus amountOfDependencies asRopedText
					foreground: eachDependencyStatus statusColor ]
			width: 100;
		column: 'Status'
			text: [ :eachDependencyStatus | 
				eachDependencyStatus statusLabel asRopedText
					foreground: eachDependencyStatus statusColor ]
			width: 220;
		contextItemLabel: 'Browse dependency status'
			action: [ :anElement :eachDependencyStatus | anElement phlow spawnObject: eachDependencyStatus ];
		contextItemLabel: 'Browse package'
			action: [ :anElement :eachDependencyStatus | 
				anElement phlow
					spawnTool: (GtPackageCoderTool forPackage: eachDependencyStatus dependencyPackage) ];
		contextItemLabel: 'Set as should depend on'
			action: [ :anElement :eachDependencyStatus | 
				self setShouldDependOn: eachDependencyStatus dependencyPackageName.
				anElement phlow fireToolUpdateWish ];
		contextItemLabel: 'Set as must not depend on'
			action: [ :anElement :eachDependencyStatus | 
				self setMustNotDependOn: eachDependencyStatus dependencyPackageName.
				anElement phlow fireToolUpdateWish ];
		actionButtonIcon: BrGlamorousVectorIcons refresh
			tooltip: 'Update'
			action: [ :aButton :aTab | 
				self refresh.
				aTab viewContentElement phlow update ]
]

{ #category : #views }
GtPackageDependencyStatuses >> gtInfoFor: aView [
	<gtView>
	| aDetailsView |
	aDetailsView := aView details
			title: 'Info';
			priority: 1;
			row: 'Package'
				value: [ package ]
				text: [ :aPackage | aPackage name ];
			row: 'Baselines'
				value: [ self baselinesToSpawn ]
				text: [ :theBaselines | 
					theBaselines asCollection
						ifEmpty: [ 'none' ]
						ifNotEmpty: [ :aCollection | 
							String
								streamContents: [ :aStream | 
									aCollection
										do: [ :eachBaseline | aStream nextPutAll: eachBaseline name ]
										separatedBy: [ aStream nextPutAll: ', ' ] ] ] ];
			row: 'Analyzed at'
				value: [ analyzedAt ]
				text: [ :aTime | aTime printString ];
			row: 'Dependencies'
				value: [ dependencies ]
				text: [ :theStatuses | theStatuses size printString ];
			row: 'Problems'
				value: [ self problems ]
				text: [ :theProblems | theProblems size printString ];
			row: 'Should validate baseline'
				value: [ self shouldValidateBaseline ]
				text: [ :aBoolean | aBoolean printString ];
			row: 'Declared rules'
				value: [ self declaredRules ]
				text: [ :theRules | 
					(theRules
						collect: [ :each | 
							each key , ': '
								, (each value
										ifNil: [ 'not declared' ]
										ifNotNil: [ :names | names size printString ]) ])
						fold: [ :a :b | a , ', ' , b ] ].
	self shouldValidateBaseline ifTrue: [ ^ aDetailsView ].
	^ aDetailsView
		actionButtonDo: [ :anAction | 
			anAction
				icon: BrGlamorousVectorIcons accept;
				label: 'Include in baseline validation';
				action: [ :aButton :aTab | 
					self markAsShouldValidateBaseline.
					aButton visibility: BlVisibility gone.
					aTab viewContentElement phlow update ] ]
]

{ #category : #views }
GtPackageDependencyStatuses >> gtLlmDeclaredRulesDataViewFor: aDataView [
	"How do the rules in the package manifest differ from the code?"

	<gtLlmDataView>
	^ aDataView
		title: 'Declared rules';
		jsonData: [ {'declaredRules' -> self declaredRulesComparison} asDictionary ]
]

{ #category : #views }
GtPackageDependencyStatuses >> gtLlmDependenciesDataViewFor: aDataView [
	"What does the package depend on, and how heavily?"

	<gtLlmDataView>
	^ aDataView
		title: 'Dependencies';
		jsonData: [ {'dependencies'
					-> (dependencies
							collect: [ :eachStatus | 
								{'package' -> eachStatus dependencyPackageName asString.
									'codeStatus' -> eachStatus codeStatusKey.
									'baselines'
										-> (eachStatus baselineStatuses
												collect: [ :each | 
													{'status' -> each statusKey.
														'names'
															-> (each baselines collect: [ :aBaseline | aBaseline name asString ]) asArray}
														asDictionary ]) asArray.
									'usageCounts' -> eachStatus usageKindCounts} asDictionary ]) asArray}
				asDictionary ]
]

{ #category : #views }
GtPackageDependencyStatuses >> gtLlmProblemsDataViewFor: aDataView [
	"Which dependencies need fixing, and why?"

	<gtLlmDataView>
	^ aDataView
		title: 'Problems';
		jsonData: [ {'problems'
					-> (self problems
							collect: [ :each | 
								{'package' -> each dependencyPackageName asString.
									'codeStatus' -> each codeStatusKey.
									'definedInBaseline' -> each isDefinedByBaseline.
									'usageCount' -> each amountOfDependencies.
									'sampleUsages' -> (each sampleUsages: 3)} asDictionary ]) asArray}
				asDictionary ]
]

{ #category : #views }
GtPackageDependencyStatuses >> gtLlmSummaryDataViewFor: aDataView [
	"Is the dependency declaration of the package consistent?"

	<gtLlmDataView>
	^ aDataView
		title: 'Summary';
		jsonData: [ {'package' -> package name asString.
				'baselines'
					-> (packageBaselines collect: [ :each | each name asString ]) asArray.
				'analyzedAt' -> analyzedAt printString.
				'dependencyCount' -> dependencies size.
				'problemCount' -> self problems size.
				'codeStatusCounts' -> self codeStatusCounts.
				'baselineStatusCounts' -> self baselineStatusCounts.
				'shouldValidateBaseline' -> self shouldValidateBaseline} asDictionary ]
]

{ #category : #printing }
GtPackageDependencyStatuses >> gtMustOnlyDependOnDiffFor: aView [
	<gtView>
	^ aView diff
		title: 'Diff';
		priority: 10;
		from: [ self declaredMustOnlyDependOnSource ];
		to: [ self mustOnlyDependOnSource ];
		fromLabel: 'Declared:';
		toLabel: 'Computed:';
		actionButtonIcon: BrGlamorousVectorIcons accept
			tooltip: 'Compile #mustOnlyDependOn in the package manifest'
			action: [ :aButton | 
				self compileMustOnlyDependOnMethod.
				aButton phlow fireToolUpdateWish ]
]

{ #category : #private }
GtPackageDependencyStatuses >> markAsShouldNotValidateBaseline [
	package packageManifest class compile:
'shouldValidateBaseline
	^ false' classified: 'testing'.
]

{ #category : #private }
GtPackageDependencyStatuses >> markAsShouldValidateBaseline [
	package packageManifest class compile:
'shouldValidateBaseline
	^ true' classified: 'testing'.
]

{ #category : #dependencies }
GtPackageDependencyStatuses >> mustNotDependOnSourceFor: aCollectionOfPackageNames [
	^ String
		streamContents: [ :aStream | 
			aStream
				nextPutAll: 'mustNotDependOn';
				cr;
				tab;
				nextPutAll: '^ {';
				cr.
			(aCollectionOfPackageNames collect: [ :each | each asString ]) asSet
				asSortedCollection
				do: [ :each | 
					aStream
						tab;
						tab;
						print: each;
						nextPut: $.;
						cr ].
			aStream
				tab;
				nextPut: $} ]
]

{ #category : #accessing }
GtPackageDependencyStatuses >> mustOnlyDependOnSource [
	^ self
		mustOnlyDependOnSourceFor: (dependencies collect: [ :each | each dependencyPackageName ])
]

{ #category : #accessing }
GtPackageDependencyStatuses >> mustOnlyDependOnSourceFor: aCollectionOfPackageNames [
	^ String
		streamContents: [ :aStream | 
			aStream
				nextPutAll: 'mustOnlyDependOn';
				cr;
				tab;
				nextPutAll: '^ ';
				nextPut: ${;
				cr.
			(aCollectionOfPackageNames collect: [ :each | each asString ]) asSet
				asSortedCollection
				do: [ :each | 
					aStream
						tab;
						tab;
						print: each;
						nextPut: $.;
						cr ].
			aStream
				tab;
				nextPut: $} ]
]

{ #category : #accessing }
GtPackageDependencyStatuses >> package [

	^ package
]

{ #category : #accessing }
GtPackageDependencyStatuses >> package: anRPackage [
	package := anRPackage.
	packageBaselines := GtDependencyAnalyzerForPackage baselinesForPackage: package
]

{ #category : #accessing }
GtPackageDependencyStatuses >> packageBaselines [
	^ packageBaselines
]

{ #category : #printing }
GtPackageDependencyStatuses >> printOn: aStream [
	aStream
		print: dependencies size;
		space;
		nextPutAll: ' dependencies of ';
		nextPutAll: package name
]

{ #category : #accessing }
GtPackageDependencyStatuses >> problems [
	^ dependencies reject: [ :each | each isOkay ]
]

{ #category : #updating }
GtPackageDependencyStatuses >> refresh [
	self
		dependencies: (GtPackageDependencyStatusAnalyzer package: package) statuses
]

{ #category : #dependencies }
GtPackageDependencyStatuses >> setMustNotDependOn: aPackageName [
	| theNames |
	theNames := (package gtDeclaredMustNotDependOn ifNil: [ #() ])
			collect: [ :eachPackage | eachPackage name ].
	package packageManifest class
		compile: (self mustNotDependOnSourceFor: (theNames copyWith: aPackageName))
		classified: 'dependencies'.
	self refresh
]

{ #category : #dependencies }
GtPackageDependencyStatuses >> setShouldDependOn: aPackageName [
	| theNames |
	theNames := (package gtDeclaredShouldDependOn ifNil: [ #() ])
			collect: [ :eachPackage | eachPackage name ].
	package packageManifest class
		compile: (self shouldDependOnSourceFor: (theNames copyWith: aPackageName))
		classified: 'dependencies'.
	self refresh
]

{ #category : #dependencies }
GtPackageDependencyStatuses >> shouldDependOnSourceFor: aCollectionOfPackageNames [
	^ String
		streamContents: [ :aStream | 
			aStream
				nextPutAll: 'shouldDependOn';
				cr;
				tab;
				nextPutAll: '^ {';
				cr.
			(aCollectionOfPackageNames collect: [ :each | each asString ]) asSet
				asSortedCollection
				do: [ :each | 
					aStream
						tab;
						tab;
						print: each;
						nextPut: $.;
						cr ].
			aStream
				tab;
				nextPut: $} ]
]

{ #category : #private }
GtPackageDependencyStatuses >> shouldValidateBaseline [
	^ package packageManifestOrNil
		ifNil: [ ^ false ]
		ifNotNil: [ :aPackageManifest |
			[ aPackageManifest shouldValidateBaseline ]
					onDNU: #shouldValidateBaseline
					do: [ :ex | false ] ]
]

{ #category : #accessing }
GtPackageDependencyStatuses >> usedPackageNames [
	^ (dependencies
		reject: [ :each | each amountOfDependencies = 0 ]
		thenCollect: [ :each | each dependencyPackageName asString ]) asSet
]
