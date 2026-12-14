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
GtPackageDependencyStatuses >> baselinesToSpawn [
	^ packageBaselines size = 1
		ifTrue: [ packageBaselines anyOne ]
		ifFalse: [ packageBaselines ]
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
GtPackageDependencyStatuses >> dependencies [

	^ dependencies
]

{ #category : #accessing }
GtPackageDependencyStatuses >> dependencies: aCollectionOfStatuses [
	dependencies := aCollectionOfStatuses.
	analyzedAt := DateAndTime now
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

{ #category : #private }
GtPackageDependencyStatuses >> shouldValidateBaseline [
	^ package packageManifestOrNil
		ifNil: [ ^ false ]
		ifNotNil: [ :aPackageManifest |
			[ aPackageManifest shouldValidateBaseline ]
					onDNU: #shouldValidateBaseline
					do: [ :ex | false ] ]
]
