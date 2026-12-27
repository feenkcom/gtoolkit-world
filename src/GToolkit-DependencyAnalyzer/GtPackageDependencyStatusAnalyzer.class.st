"
I compute a {{gtClass:GtPackageDependencyStatuses}} report for the dependencies of a {{gtClass:Package}}. I combine the code dependencies of the package ({{gtMethod:Package>>#gtDependencies}}), the declared rules (must not, should, must only depend on), and the baseline information obtained from {{gtClass:GtDependencyAnalyzerEasy}}.
"
Class {
	#name : #GtPackageDependencyStatusAnalyzer,
	#superclass : #Object,
	#instVars : [
		'package'
	],
	#category : #'GToolkit-DependencyAnalyzer-Status'
}

{ #category : #'instance creation' }
GtPackageDependencyStatusAnalyzer class >> package: aPackage [
	^ self new package: aPackage
]

{ #category : #analyzing }
GtPackageDependencyStatusAnalyzer >> addBaselineInformationTo: aCollectionOfStatuses [
	| anAnalyzer aContext explicitPackages implicitPackages preloadedPackages |
	anAnalyzer := GtDependencyAnalyzerEasy analyzePackageNamed: package name.
	aContext := GtDependencyAnalyzerContext new.

	explicitPackages := GtDependencyAnalyzerPackageFromBaselineNameMap
			withPackages: (anAnalyzer directlyRequiredPackagesWithContext: aContext).
	implicitPackages := GtDependencyAnalyzerPackageFromBaselineNameMap
			withPackages: (anAnalyzer indirectlyRequiredPackagesWithContext: aContext).
	preloadedPackages := GtDependencyAnalyzerPackageFromBaselineNameMap
			withPackages: (anAnalyzer preloadedPackagesWithContext: aContext).

	aCollectionOfStatuses
		do: [ :eachStatus | 
			| aName |
			aName := eachStatus dependencyPackageName.
			(explicitPackages hasPackageNamed: aName)
				ifTrue: [ eachStatus
						explicitBaselines: (explicitPackages baselinesForPackageNamed: aName) ].
			(implicitPackages hasPackageNamed: aName)
				ifTrue: [ eachStatus
						implicitBaselines: (implicitPackages baselinesForPackageNamed: aName) ].
			(preloadedPackages hasPackageNamed: aName)
				ifTrue: [ eachStatus
						preloadedBaselines: (preloadedPackages baselinesForPackageNamed: aName) ] ]
]

{ #category : #analyzing }
GtPackageDependencyStatusAnalyzer >> addMissingDeclaredDependenciesTo: aStatusesByPackage [
	(package gtDeclaredShouldDependOn ifNil: [ #() ]) asSet
		do: [ :eachPackage | 
			aStatusesByPackage
				at: eachPackage
				ifAbsentPut: [ GtPackageDependencyStatus new
						package: package;
						dependencyPackage: eachPackage;
						dependencies: #();
						codeNoLongerDependes;
						yourself ] ]
]

{ #category : #analyzing }
GtPackageDependencyStatusAnalyzer >> analyze [
	^ GtPackageDependencyStatuses new
		package: package;
		dependencies: self statuses
]

{ #category : #analyzing }
GtPackageDependencyStatusAnalyzer >> codeStatusesByPackage [
	| mustNotDependOn mustOnlyDependOn |
	mustNotDependOn := (package gtDeclaredMustNotDependOn ifNil: [ #() ]) asSet.
	mustOnlyDependOn := package gtDeclaredMustOnlyDependOn
			ifNotNil: [ :anArray | anArray asSet ].

	^ (package gtDependencies groupedBy: [ :each | each toPackage ]) associations
		collect: [ :eachAssociation | 
			| eachStatus |
			eachStatus := GtPackageDependencyStatus new
					package: package;
					dependencyPackage: eachAssociation key;
					dependencies: eachAssociation value.
			(mustNotDependOn includes: eachAssociation key)
				ifTrue: [ eachStatus codeMustNotDepend ]
				ifFalse: [ mustOnlyDependOn
						ifNotNil: [ (mustOnlyDependOn includes: eachAssociation key)
								ifTrue: [ eachStatus codeOkay ]
								ifFalse: [ eachStatus codeShouldNotDepend ] ] ].
			eachAssociation key -> eachStatus ]
		as: Dictionary
]

{ #category : #accessing }
GtPackageDependencyStatusAnalyzer >> package [
	^ package
]

{ #category : #accessing }
GtPackageDependencyStatusAnalyzer >> package: aPackage [
	package := aPackage
]

{ #category : #analyzing }
GtPackageDependencyStatusAnalyzer >> statuses [
	| theStatusesByPackage |
	theStatusesByPackage := self codeStatusesByPackage.
	self addMissingDeclaredDependenciesTo: theStatusesByPackage.
	self addBaselineInformationTo: theStatusesByPackage values.
	^ theStatusesByPackage values
		sorted: [ :a :b | a dependencyPackageName < b dependencyPackageName ]
]
