"
Examples of GtPharoPackageDependenciesConstraint, based on the dummy GtDependencyExample-* packages.
"
Class {
	#name : #GtPharoPackageDependenciesConstraintExamples,
	#superclass : #Object,
	#category : #'GToolkit-Constraints-Examples'
}

{ #category : #examples }
GtPharoPackageDependenciesConstraintExamples >> ignoredCases [
	<gtExample>
	<return: #GtPharoPackageDependenciesConstraint>
	| aConstraint aManifestClass |
	aConstraint := GtPharoPackageDependenciesConstraint new.
	aManifestClass := 'GtDependencyExample-Subject' asPackage packageManifestOrNil.
	#(mustOnlyDependOn mustNotDependOn shouldDependOn)
		do: [ :each | 
			self
				assert: ((aConstraint ignoredCases collect: [ :aCase | aCase key ])
						includes: aManifestClass class >> each) ].
	^ aConstraint
]

{ #category : #examples }
GtPharoPackageDependenciesConstraintExamples >> ignoredPackageRules [
	<gtExample>
	<return: #GtPharoPackageDependenciesConstraint>
	| aConstraint aPackage aManifest |
	aConstraint := GtPharoPackageDependenciesConstraint new.
	aPackage := 'GtDependencyExample-Subject' asPackage.
	aManifest := aPackage packageManifestOrNil.	"The rules are violated, but the manifest asks to ignore them."
	self
		assert: (aConstraint package: aPackage mustNotDependOn: aManifest mustNotDependOn)
				isNotEmpty.
	self assert: (aConstraint packageIssuesOf: aPackage name) isEmpty.
	#(mustOnlyDependOn mustNotDependOn shouldDependOn)
		do: [ :each | self assert: (aConstraint shouldIgnoreRule: each of: aManifest) ].
	self assert: (aConstraint shouldIgnoreRule: #undeclaredRule of: aManifest) not.
	^ aConstraint
]
