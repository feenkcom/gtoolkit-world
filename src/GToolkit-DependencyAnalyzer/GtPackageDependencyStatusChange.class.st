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

{ #category : #accessing }
GtPackageDependencyStatusChange >> beforeGroupLabel [
	^ before ifNotNil: [ :aStatus | aStatus statusLabel ]
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> beforeStatusLabel [
	^ before ifNil: [ '-' ] ifNotNil: [ :aStatus | aStatus statusLabel ]
]

{ #category : #accessing }
GtPackageDependencyStatusChange >> color [
	self isUnchanged ifTrue: [ ^ Color gray ].
	self isRemoved ifTrue: [ ^ Color gray darker ].
	^ after statusColor
]

{ #category : #views }
GtPackageDependencyStatusChange >> iconElement [
	self isAdded
		ifTrue: [ ^ BrGlamorousVectorIcons add asElement background: self kindColor ].
	self isRemoved
		ifTrue: [ ^ BrGlamorousVectorIcons remove asElement background: self kindColor ].
	self isChanged
		ifTrue: [ ^ BrGlamorousVectorIcons edit asElement
				border: (BlBorder paint: self kindColor width: 1.5) ].
	^ BlElement new
		size: 16 @ 16;
		addChild: (BlElement new
				size: 4 @ 4;
				relocate: 6 @ 6;
				geometry: BlCircleGeometry new;
				background: self kindColor)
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
								or: [ before amountOfDependencies ~= after amountOfDependencies ] ] ] ]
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
GtPackageDependencyStatusChange >> kindColor [
	self isAdded ifTrue: [ ^ Color green muchDarker ].
	self isRemoved ifTrue: [ ^ Color red darker ].
	self isChanged
		ifTrue: [ ^ Color
				r: 0.9
				g: 0.7
				b: 0.0 ].
	^ Color gray muchLighter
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
