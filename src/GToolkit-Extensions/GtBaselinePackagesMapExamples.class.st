"
I show the Packages map of a baseline (ConfigurationOf class>>#paintPackagesMapWith:): a node for each package and required project, an edge for each requirement.
"
Class {
	#name : #GtBaselinePackagesMapExamples,
	#superclass : #Object,
	#category : #'GToolkit-Extensions-Examples'
}

{ #category : #examples }
GtBaselinePackagesMapExamples >> brickPackagesMap [
	"The package names and the requirements of BaselineOfBrick are Strings and Symbols: every requirement gets its edge"

	<gtExample>
	<return: #GtMondrian>
	| mondrian version expected |
	mondrian := GtMondrian new.
	BaselineOfBrick paintPackagesMapWith: mondrian.
	version := BaselineOfBrick project version.
	expected := version packages size + version projects size
			+ (version packages inject: 0 into: [ :aSum :aPackage | aSum + aPackage requires size ]).
	self assert: mondrian root children size equals: expected.
	^ mondrian
]
