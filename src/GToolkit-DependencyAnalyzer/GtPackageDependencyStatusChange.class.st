"
I describe how the dependency of a package on one other package differs between two {{gtClass:GtPackageDependencyStatuses}} reports. I hold the {{gtClass:GtPackageDependencyStatus}} before and after, either of which is nil when the dependency is absent in that report. I am created by {{gtClass:GtPackageDependencyStatusesComparison}}.
"
Class {
	#name : #GtPackageDependencyStatusChange,
	#superclass : #Object,
	#instVars : [
		'packageName',
		'before',
		'after'
	],
	#category : #'GToolkit-DependencyAnalyzer-Status'
}

{ #category : #'instance creation' }
GtPackageDependencyStatusChange class >> packageName: aName before: aBeforeStatusOrNil after: anAfterStatusOrNil [
	^ self new
		packageName: aName;
		before: aBeforeStatusOrNil;
		after: anAfterStatusOrNil
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> after [
	^ after
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> after: aStatusOrNil [
	after := aStatusOrNil
]

{ #category : #views }
GtPackageDependencyStatusChange >> afterColorIn: aStatusTheme [
	^ after
		ifNil: [ aStatusTheme neutralBorderColor ]
		ifNotNil: [ :aStatus | aStatus statusColor ]
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> afterGroupLabel [
	^ after ifNotNil: [ :aStatus | aStatus statusLabel ]
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> afterStatusLabel [
	^ after ifNil: [ '-' ] ifNotNil: [ :aStatus | aStatus statusLabel ]
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> amountsLabel [
	^ (before
		ifNil: [ '-' ]
		ifNotNil: [ :aStatus | aStatus amountOfDependencies printString ]) , ' -> '
		, (after
				ifNil: [ '-' ]
				ifNotNil: [ :aStatus | aStatus amountOfDependencies printString ])
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> before [
	^ before
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> before: aStatusOrNil [
	before := aStatusOrNil
]

{ #category : #views }
GtPackageDependencyStatusChange >> beforeColorIn: aStatusTheme [
	^ before
		ifNil: [ aStatusTheme neutralBorderColor ]
		ifNotNil: [ :aStatus | aStatus statusColor ]
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> beforeGroupLabel [
	^ before ifNotNil: [ :aStatus | aStatus statusLabel ]
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> beforeStatusLabel [
	^ before ifNil: [ '-' ] ifNotNil: [ :aStatus | aStatus statusLabel ]
]

{ #category : #comparing }
GtPackageDependencyStatusChange >> dependencyKeysOf: aStatus [
	^ (aStatus dependencies
		collect: [ :each | 
			each class name asString , '|' , each from printString , '|'
				, each to printString ]) asSet
]

{ #category : #views }
GtPackageDependencyStatusChange >> iconElementIn: aStatusTheme [
	self isAdded
		ifTrue: [ ^ BrGlamorousVectorIcons add asElement
				background: (self kindBorderColorIn: aStatusTheme) ].
	self isRemoved
		ifTrue: [ ^ BrGlamorousVectorIcons remove asElement
				background: (self kindBorderColorIn: aStatusTheme) ].
	self isChanged
		ifTrue: [ ^ BrGlamorousVectorIcons edit asElement
				border: (BlBorder paint: (self kindBorderColorIn: aStatusTheme) width: 1.5) ].
	^ BlElement new
		size: 16 @ 16;
		addChild: (BlElement new
				size: 4 @ 4;
				relocate: 6 @ 6;
				geometry: BlCircleGeometry new;
				background: (self kindBackgroundColorIn: aStatusTheme);
				border: (BlBorder paint: (self kindBorderColorIn: aStatusTheme) width: 1))
]

{ #category : #testing }
GtPackageDependencyStatusChange >> isAdded [
	^ before isNil and: [ after isNotNil ]
]

{ #category : #testing }
GtPackageDependencyStatusChange >> isChanged [
	^ before isNotNil
		and: [ after isNotNil
				and: [ before statusLabel ~= after statusLabel
						or: [ before baselineStatusLabel ~= after baselineStatusLabel
								or: [ before amountOfDependencies ~= after amountOfDependencies
										or: [ (self dependencyKeysOf: before) ~= (self dependencyKeysOf: after) ] ] ] ] ]
]

{ #category : #testing }
GtPackageDependencyStatusChange >> isRemoved [
	^ before isNotNil and: [ after isNil ]
]

{ #category : #testing }
GtPackageDependencyStatusChange >> isUnchanged [
	^ self isAdded not and: [ self isRemoved not and: [ self isChanged not ] ]
]

{ #category : #views }
GtPackageDependencyStatusChange >> kindBackgroundColorIn: aStatusTheme [
	self isAdded ifTrue: [ ^ aStatusTheme successBackgroundColor ].
	self isRemoved ifTrue: [ ^ aStatusTheme errorBackgroundColor ].
	self isChanged ifTrue: [ ^ aStatusTheme changesBackgroundColor ].
	^ aStatusTheme neutralBackgroundColor
]

{ #category : #views }
GtPackageDependencyStatusChange >> kindBorderColorIn: aStatusTheme [
	self isAdded ifTrue: [ ^ aStatusTheme successBorderColor ].
	self isRemoved ifTrue: [ ^ aStatusTheme errorBorderColor ].
	self isChanged ifTrue: [ ^ aStatusTheme failureBorderColor ].
	^ aStatusTheme neutralBorderColor
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> kindLabel [
	self isAdded ifTrue: [ ^ 'Added' ].
	self isRemoved ifTrue: [ ^ 'Removed' ].
	self isChanged ifTrue: [ ^ 'Changed' ].
	^ 'Unchanged'
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> packageName [
	^ packageName
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> packageName: aName [
	packageName := aName
]

{ #category : #printing }
GtPackageDependencyStatusChange >> printOn: aStream [
	aStream
		nextPutAll: packageName asString;
		nextPutAll: ' (';
		nextPutAll: self kindLabel;
		nextPut: $)
]
