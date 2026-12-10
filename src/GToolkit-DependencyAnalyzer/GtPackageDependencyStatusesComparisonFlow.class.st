"
I draw a {{gtClass:GtPackageDependencyStatusesComparison}} as a before and after graph. Dependency statuses are grouped by status label in two columns. Each depended-on package is a node in the column of the report that contains it, and a line connects its nodes when it is present in both. Nodes and lines are colored by the kind of change, so packages that moved between status groups, for example from an issue to okay, are visible as lines between groups.
"
Class {
	#name : #GtPackageDependencyStatusesComparisonFlow,
	#superclass : #BrStencil,
	#instVars : [
		'comparison',
		'showsUnchanged'
	],
	#category : #'GToolkit-DependencyAnalyzer-Status'
}

{ #category : #'instance creation' }
GtPackageDependencyStatusesComparisonFlow class >> on: aComparison [
	^ self new comparison: aComparison
]

{ #category : #private }
GtPackageDependencyStatusesComparisonFlow >> addNodeFor: aChange side: aSide at: aPoint to: aRoot [
	| aDot aLabel |
	aDot := BlElement new
			size: 12 @ 12;
			geometry: BlCircleGeometry new;
			background: aChange kindColor;
			border: (BlBorder paint: aChange kindColor darker width: 1);
			addAptitude: (BrGlamorousWithExplicitTooltipAptitude
					text: aChange packageName asString , ' (' , aChange kindLabel , ')');
			when: BlClickEvent
				do: [ :anEvent | 
					anEvent target phlow spawnObject: aChange.
					anEvent consumed: true ].
	aLabel := BrLabel new
			aptitude: BrGlamorousLabelAptitude;
			text: aChange packageName asString.
	aSide = #before
		ifTrue: [ aLabel
				alignCenterRight;
				constraintsDo: [ :c | 
					c horizontal exact: 270.
					c vertical fitContent ].
			aLabel relocate: aPoint x @ (aPoint y - 2).
			aDot relocate: (aPoint x + 280) @ aPoint y ]
		ifFalse: [ aDot relocate: aPoint.
			aLabel relocate: (aPoint x + 18) @ (aPoint y - 2) ].
	aRoot addChild: aLabel.
	aRoot addChild: aDot.
	^ aDot
]

{ #category : #accessing }
GtPackageDependencyStatusesComparisonFlow >> comparison [
	^ comparison
]

{ #category : #accessing }
GtPackageDependencyStatusesComparisonFlow >> comparison: aComparison [
	comparison := aComparison
]

{ #category : #api }
GtPackageDependencyStatusesComparisonFlow >> create [
	| aRoot theChanges aY theBeforeDots theAfterDots |
	theChanges := self shownChanges.
	aRoot := BlElement new
			clipChildren: false;
			padding: (BlInsets all: 20);
			constraintsDo: [ :c | 
				c horizontal fitContent.
				c vertical fitContent ];
			background: Color white.
	theBeforeDots := IdentityDictionary new.
	theAfterDots := IdentityDictionary new.
	aRoot addChild: ((self headingFor: 'Before') relocate: 0 @ 0).
	aRoot addChild: ((self headingFor: 'After') relocate: 420 @ 0).
	theChanges
		ifEmpty: [ aRoot addChild: ((self headingFor: 'No differences') relocate: 150 @ 30) ].
	aY := 30.
	(self groupLabelsOf: theChanges)
		do: [ :eachLabel | 
			| theBefore theAfter |
			theBefore := theChanges select: [ :each | each beforeGroupLabel = eachLabel ].
			theAfter := theChanges select: [ :each | each afterGroupLabel = eachLabel ].
			aRoot addChild: ((self headingFor: eachLabel) relocate: 150 @ aY).
			aY := aY + 26.
			theBefore
				withIndexDo: [ :eachChange :anIndex | 
					theBeforeDots
						at: eachChange
						put: (self
								addNodeFor: eachChange
								side: #before
								at: 0 @ (aY + ((anIndex - 1) * 20))
								to: aRoot) ].
			theAfter
				withIndexDo: [ :eachChange :anIndex | 
					theAfterDots
						at: eachChange
						put: (self
								addNodeFor: eachChange
								side: #after
								at: 420 @ (aY + ((anIndex - 1) * 20))
								to: aRoot) ].
			aY := aY + ((theBefore size max: theAfter size) * 20) + 14 ].
	theChanges
		do: [ :eachChange | 
			(theBeforeDots at: eachChange ifAbsent: [ nil ])
				ifNotNil: [ :aBeforeDot | 
					(theAfterDots at: eachChange ifAbsent: [ nil ])
						ifNotNil: [ :anAfterDot | 
							aRoot
								addChild: (self
										lineFrom: aBeforeDot
										to: anAfterDot
										for: eachChange) ] ] ].
	^ aRoot
]

{ #category : #private }
GtPackageDependencyStatusesComparisonFlow >> groupLabelsOf: theChanges [
	| theLabels |
	theLabels := Set new.
	theChanges
		do: [ :each | 
			each beforeGroupLabel ifNotNil: [ :aLabel | theLabels add: aLabel ].
			each afterGroupLabel ifNotNil: [ :aLabel | theLabels add: aLabel ] ].
	^ theLabels
		sorted: [ :a :b | 
			| aIsOkay bIsOkay |
			aIsOkay := a beginsWith: 'Defined'.
			bIsOkay := b beginsWith: 'Defined'.
			aIsOkay = bIsOkay ifTrue: [ a < b ] ifFalse: [ aIsOkay ] ]
]

{ #category : #private }
GtPackageDependencyStatusesComparisonFlow >> headingFor: aString [
	^ BrLabel new
		aptitude: BrGlamorousLabelAptitude new bold;
		text: aString
]

{ #category : #private }
GtPackageDependencyStatusesComparisonFlow >> lineFrom: aSourceDot to: aTargetDot for: aChange [
	^ BlParabollaArcElement new
		curvatureFraction: 0.05;
		fromAnchor: (BlElementCenterRightAnchor referenceElement: aSourceDot relatedTo: aTargetDot);
		toAnchor: (BlElementCenterLeftAnchor referenceElement: aTargetDot relatedTo: aSourceDot);
		zIndex: -1;
		constraintsDo: [ :constraints | constraints ignoreByLayout ];
		border: (BlBorder
				paint: aChange kindColor
				width: (aChange isUnchanged ifTrue: [ 1 ] ifFalse: [ 2 ]))
]

{ #category : #private }
GtPackageDependencyStatusesComparisonFlow >> shownChanges [
	^ self showsUnchanged
		ifTrue: [ comparison changes ]
		ifFalse: [ comparison differences ]
]

{ #category : #accessing }
GtPackageDependencyStatusesComparisonFlow >> showsUnchanged [
	^ showsUnchanged ifNil: [ true ]
]

{ #category : #accessing }
GtPackageDependencyStatusesComparisonFlow >> showsUnchanged: aBoolean [
	showsUnchanged := aBoolean
]
