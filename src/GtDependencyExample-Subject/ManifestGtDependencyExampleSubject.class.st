"
Rules that GtDependencyExample-Subject violates on purpose, for dependency analyzer examples.
"
Class {
	#name : #ManifestGtDependencyExampleSubject,
	#superclass : #PackageManifest,
	#category : #'GtDependencyExample-Subject-Manifest'
}

{ #category : #'meta-data - dependency analyser' }
ManifestGtDependencyExampleSubject class >> mustNotDependOn [
	<gtIgnoreConstraint: #GtPharoPackageDependenciesConstraint>
	^ #(#'GtDependencyExample-Forbidden')
]

{ #category : #'meta-data - dependency analyser' }
ManifestGtDependencyExampleSubject class >> mustOnlyDependOn [
	<gtIgnoreConstraint: #GtPharoPackageDependenciesConstraint>
	^ #(#'GtDependencyExample-Used' #'GtDependencyExample-Unused' #Kernel)
]

{ #category : #'meta-data - dependency analyser' }
ManifestGtDependencyExampleSubject class >> shouldDependOn [
	<gtIgnoreConstraint: #GtPharoPackageDependenciesConstraint>
	^ #(#'GtDependencyExample-Unused')
]
