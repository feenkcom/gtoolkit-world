"
I draw a {{gtClass:GtPackageDependencyStatusesComparison}} as a before and after graph on a grid with five columns: names before, circles before, a fixed-width gap, circles after, and names after. The ""Before"" and ""After"" labels are in the first and last columns, and the status group headings are in the first column, aligned to the right. Each package is a circle in the column of the report that contains it, and a line connects its circles when it is present in both. Circles and lines are colored by the kind of change.
"
Class {
	#name : #GtPackageDependencyStatusesComparisonFlowElement,
	#superclass : #BlElement,
	#instVars : [
		'comparison',
		'showsUnchanged',
		'beforeDots',
		'afterDots'
	],
	#category : #'GToolkit-DependencyAnalyzer-Status'
}

{ #category : #'instance creation' }
GtPackageDependencyStatusesComparisonFlowElement class >> comparison: aComparison showsUnchanged: aBoolean [
	^ self new
		comparison: aComparison;
		showsUnchanged: aBoolean;
		build;
		yourself
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> addDotFor: aChange [
	| aDot aStatusTheme |
	aStatusTheme := self theme status.
	aDot := BlElement new
			size: 12 @ 12;
			geometry: BlCircleGeometry new;
			background: (aChange kindBackgroundColorIn: aStatusTheme);
			border: (BlBorder paint: (aChange kindBorderColorIn: aStatusTheme) width: 1);
			constraintsDo: [ :c | 
				c grid horizontal alignCenter.
				c grid vertical alignCenter ];
			addAptitude: (BrGlamorousWithExplicitTooltipAptitude
					text: aChange packageName asString , ' (' , aChange kindLabel , ')');
			when: BlClickEvent
				do: [ :anEvent | 
					anEvent target phlow spawnObject: aChange.
					anEvent consumed: true ].
	self addChild: aDot.
	^ aDot
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> addGroupHeading: aString [
	self
		addChild: ((self headingCell: aString)
				constraintsDo: [ :c | c grid horizontal alignRight ];
				margin: (BlInsets top: 10);
				yourself).
	self addChild: self emptyCell.
	self addChild: self gapCell.
	self addChild: self emptyCell.
	self addChild: self emptyCell
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> addHeaderRow [
	self
		addChild: ((self headingCell: 'Before')
				constraintsDo: [ :c | c grid horizontal alignRight ];
				yourself).
	self addChild: self emptyCell.
	self addChild: self gapCell.
	self addChild: self emptyCell.
	self
		addChild: ((self headingCell: 'After')
				constraintsDo: [ :c | c grid horizontal alignLeft ];
				yourself)
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> addRowBefore: aBeforeChangeOrNil after: anAfterChangeOrNil [
	aBeforeChangeOrNil
		ifNil: [ self addChild: self emptyCell.
			self addChild: self emptyCell ]
		ifNotNil: [ :aChange | 
			self
				addChild: ((self nameCell: aChange)
						constraintsDo: [ :c | c grid horizontal alignRight ];
						yourself).
			beforeDots at: aChange put: (self addDotFor: aChange) ].
	self addChild: self gapCell.
	anAfterChangeOrNil
		ifNil: [ self addChild: self emptyCell.
			self addChild: self emptyCell ]
		ifNotNil: [ :aChange | 
			afterDots at: aChange put: (self addDotFor: aChange).
			self
				addChild: ((self nameCell: aChange)
						constraintsDo: [ :c | c grid horizontal alignLeft ];
						yourself) ]
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> build [
	| theChanges |
	theChanges := self shownChanges.
	self addHeaderRow.
	theChanges ifEmpty: [ self addGroupHeading: 'No differences' ].
	(self groupLabelsOf: theChanges)
		do: [ :eachLabel | 
			| theBefore theAfter |
			theBefore := theChanges select: [ :each | each beforeGroupLabel = eachLabel ].
			theAfter := theChanges select: [ :each | each afterGroupLabel = eachLabel ].
			self addGroupHeading: eachLabel.
			1
				to: (theBefore size max: theAfter size)
				do: [ :anIndex | 
					self
						addRowBefore: (theBefore at: anIndex ifAbsent: [ nil ])
						after: (theAfter at: anIndex ifAbsent: [ nil ]) ] ].
	theChanges
		do: [ :eachChange | 
			(beforeDots at: eachChange ifAbsent: [ nil ])
				ifNotNil: [ :aBeforeDot | 
					(afterDots at: eachChange ifAbsent: [ nil ])
						ifNotNil: [ :anAfterDot | 
							self
								addChild: (self
										lineFrom: aBeforeDot
										to: anAfterDot
										for: eachChange) ] ] ]
]

{ #category : #accessing }
GtPackageDependencyStatusesComparisonFlowElement >> comparison [
	^ comparison
]

{ #category : #accessing }
GtPackageDependencyStatusesComparisonFlowElement >> comparison: aComparison [
	comparison := aComparison
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> emptyCell [
	^ BlElement new size: 1 @ 16
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> gapCell [
	^ BlElement new size: 120 @ 16
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> groupLabelsOf: theChanges [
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

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> headingCell: aString [
	^ BrLabel new
		aptitude: BrGlamorousLabelAptitude new bold;
		text: aString;
		constraintsDo: [ :c | c grid horizontal alignCenter ]
]

{ #category : #initialization }
GtPackageDependencyStatusesComparisonFlowElement >> initialize [
	super initialize.
	showsUnchanged := true.
	beforeDots := IdentityDictionary new.
	afterDots := IdentityDictionary new.
	self
		layout: (BlGridLayout horizontal
				columnCount: 5;
				cellSpacing: 4);
		constraintsDo: [ :c | 
			c horizontal fitContent.
			c vertical fitContent ];
		clipChildren: false;
		padding: (BlInsets all: 20);
		background: Color white
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> lineFrom: aSourceDot to: aTargetDot for: aChange [
	| aStatusTheme aColor |
	aStatusTheme := self theme status.
	aColor := aChange isUnchanged
			ifTrue: [ aStatusTheme neutralBackgroundColor ]
			ifFalse: [ aChange kindBorderColorIn: aStatusTheme ].
	^ BlParabollaArcElement new
		curvatureFraction: 0.05;
		fromAnchor: (BlElementCenterRightAnchor referenceElement: aSourceDot relatedTo: aTargetDot);
		toAnchor: (BlElementCenterLeftAnchor referenceElement: aTargetDot relatedTo: aSourceDot);
		zIndex: -1;
		constraintsDo: [ :constraints | constraints ignoreByLayout ];
		border: (BlBorder
				paint: aColor
				width: (aChange isUnchanged ifTrue: [ 1 ] ifFalse: [ 2 ]))
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> nameCell: aChange [
	^ BrLabel new
		aptitude: BrGlamorousLabelAptitude;
		text: aChange packageName asString;
		constraintsDo: [ :c | c grid vertical alignCenter ]
]

{ #category : #building }
GtPackageDependencyStatusesComparisonFlowElement >> shownChanges [
	^ showsUnchanged
		ifTrue: [ comparison changes ]
		ifFalse: [ comparison differences ]
]

{ #category : #accessing }
GtPackageDependencyStatusesComparisonFlowElement >> showsUnchanged [
	^ showsUnchanged
]

{ #category : #accessing }
GtPackageDependencyStatusesComparisonFlowElement >> showsUnchanged: aBoolean [
	showsUnchanged := aBoolean
]
