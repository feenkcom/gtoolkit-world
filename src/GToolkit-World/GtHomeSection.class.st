Class {
	#name : #GtHomeSection,
	#superclass : #BrStencil,
	#instVars : [
		'priority'
	],
	#category : #'GToolkit-World-Sections'
}

{ #category : #action }
GtHomeSection class >> gtUpdateGtWorldActionFor: anAction [
	<gtAction>
	<gtClassAction>
	^anAction button
		tooltip: 'Update GT World';
		priority: 20;
		icon: BrGlamorousVectorIcons refresh;
		action: [ :aButton | 
			GtWorld requestAllInstancesHomeUpdate]
]

{ #category : #testing }
GtHomeSection class >> isAbstract [ 
	^ self name = #GtHomeSection 
]

{ #category : #testing }
GtHomeSection >> isEmptySection [
	^ false
]

{ #category : #'instance creation' }
GtHomeSection >> newAddCardWithTooltip: aTooltip size: aPoint action: aBlock [
	| anAddButton |
	anAddButton := BrButton new
			aptitude: BrGlamorousButtonWithIconCircularAptitude;
			icon: BrGlamorousVectorIcons add asElement;
			label: aTooltip;
			beHugeSize;
			constraintsDo: [ :c | 
				c frame horizontal alignCenter.
				c frame vertical alignCenter ];
			action: aBlock.

	^ BrFrame new
		exact: aPoint;
		padding: (BlInsets all: 1);
		margin: (BlInsets
				top: self spaceGap
				left: 2 * self spaceGap
				bottom: self spaceGap
				right: 2 * self spaceGap);
		addChild: anAddButton
]

{ #category : #'instance creation' }
GtHomeSection >> newCardsContainer [
	^ BlElement new
		layout: BlFlowLayout new;
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical fitContent ];
		padding: (BlInsets all: 0)
]

{ #category : #'instance creation' }
GtHomeSection >> newDocCardForClass: aClass [
	^ self
		newHeaderCardWithTitle: 'Doc'
		description: aClass name
		size: 150 @ 200
		content: (GtHomeDocumentCardElement forClass: aClass) matchParent
		action: [ :card | 
			self
				showSpaceWithIcon: BrGlamorousVectorIcons file
				title: aClass name
				with: (GtPagerSettings usedPager
						createWrappedOn: (LeCoderCommentElement coderElementFor: aClass name))
				from: card ]
]

{ #category : #'instance creation' }
GtHomeSection >> newHeaderCardWithTitle: aTitle description: aDescription size: aPoint content: anElement action: aBlock [
	| container |
	container := BrButton new
			size: aPoint;
			layout: BlLinearLayout vertical;
			aptitude: (BrGlamorousButtonExteriorAptitude new borderPaint: Color transparent)
					+ BrGlamorousButtonWithLabelTooltipAptitude2 new + BrShadowAptitude new;
			label: aDescription;
			padding: (BlInsets all: 1);
			margin: (BlInsets
					top: self spaceGap
					left: 2 * self spaceGap
					bottom: 2 * self spaceGap
					right: 2 * self spaceGap);
			geometry: (BlRoundedRectangleGeometry cornerRadius: 2);
			action: aBlock.

	^ container addChild: anElement preventMeAndChildrenMouseEvents
]

{ #category : #'instance creation' }
GtHomeSection >> newHeaderCardWithTitle: aTitle description: aDescription width: aWidth content: anElement action: aBlock [
	| container |
	container := BrButton new
			constraintsDo: [ :c | 
				c vertical fitContent.
				c horizontal exact: aWidth ];
			layout: BlLinearLayout vertical;
			aptitude: (BrGlamorousButtonExteriorAptitude new borderPaint: Color transparent)
					+ BrGlamorousButtonWithLabelTooltipAptitude2 new + BrShadowAptitude new;
			label: aDescription;
			padding: (BlInsets all: 1);
			margin: (BlInsets
					top: self spaceGap
					left: 2 * self spaceGap
					bottom: self spaceGap * 2
					right: 2 * self spaceGap);
			geometry: (BlRoundedRectangleGeometry cornerRadius: 2);
			action: aBlock.
	^ container addChild: anElement preventMeAndChildrenMouseEvents
]

{ #category : #'instance creation' }
GtHomeSection >> newInspectorCardForObject: anObject [
	^ self
		newHeaderCardWithTitle: 'Inspector'
		description: anObject gtDisplayString
		size: 200 @ 150
		content: (((GtInspector newOn: anObject)
				constraintsDo: [ :c | 
					c horizontal exact: 400.
					c vertical exact: 300 ];
				asScalableElement) margin: (BlInsets top: 5))
		action: [ :card | 
			self
				showSpaceWithTitle: anObject gtDisplayString
				with: (GtPagerSettings usedPager
						createWrappedOn: (GtInspectorTool forObject: anObject))
				from: card ]
]

{ #category : #'instance creation' }
GtHomeSection >> newLepiterPageCardForPageNamed: aPageTitle inDatabaseNamed: aDatabaseName withTitle: aCardTitle andDescription: aDescription [
				
	^ self
		newHeaderCardWithTitle: aCardTitle
		description: aDescription
		size: 200@150
		content:
			(BrLabel new
				text: aCardTitle;
				aptitude: BrGlamorousLabelAptitude new
					bold;
				padding: (BlInsets all: 20)) asScalableElement
		action: [ :card | 
			| targetDatabase startPage |
			targetDatabase := aDatabaseName 
				ifNil: [ LeDatabasesRegistry default currentLoadedDefaultLogicalDatabase ] 
				ifNotNil: [ LeDatabasesRegistry default currentLoadedDefaultLogicalDatabase 
					databaseNamed: aDatabaseName ].
			startPage := targetDatabase pageNamed: aPageTitle.
				
			GtWorldUtility 
				showSpaceWithTitle: startPage title
				inPagerWith: [ startPage
					asLepiterPagePhlowTool asElementDo: [ :e | e ] ] asStencil
				from: card ]
]

{ #category : #'instance creation' }
GtHomeSection >> newLepiterPageCardForPageNamed: aPageTitle withTitle: aCardTitle andDescription: aDescription [				
	
	^ self 
		newLepiterPageCardForPageNamed: aPageTitle 
		inDatabaseNamed: nil 
		withTitle: aCardTitle 
		andDescription: aDescription
]

{ #category : #'instance creation' }
GtHomeSection >> newSectionButton [

	^ BrButton new
		padding: self newSectionTitlePaddingInsets
]

{ #category : #'instance creation' }
GtHomeSection >> newSectionButtonWithIcon: anIcon [

	^ self newSectionButton 
		aptitude: BrGlamorousButtonWithIconAptitude;
		icon: anIcon asElement
]

{ #category : #'instance creation' }
GtHomeSection >> newSectionContainer [
	^ BlElement new
		layout: BlLinearLayout vertical;
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical fitContent ]
]

{ #category : #'instance creation' }
GtHomeSection >> newSectionTitle: aString [
	^ BrLabel new
		aptitude: (BrGlamorousMetadataLabelAptitude new fontSize: 14);
		padding: self newSectionTitlePaddingInsets;
		text: aString
]

{ #category : #'instance creation' }
GtHomeSection >> newSectionTitleContainer [
	^ BrHorizontalPane new
		vFitContent;
		hFitContent.
]

{ #category : #'instance creation' }
GtHomeSection >> newSectionTitlePaddingInsets [
	^ BlInsets left: self sectionPaddingLeftInsets
]

{ #category : #'instance creation' }
GtHomeSection >> newShowCardWithTitle: aString slideshow: aSlideShowBlock description: aDescription [
	^ self
		newHeaderCardWithTitle: 'Slideshow'
		description: aDescription
		size: 200@150
		content:
			(aSlideShowBlock value slides first asElement
				size: 800@600;
				padding: (BlInsets all: 10);
				beInSingleCompositionLayer) asScalableElement
		action: [ :card | 
			self
				showSpaceWithTitle: aString
				with: aSlideShowBlock value
				from: card ]
]

{ #category : #'instance creation' }
GtHomeSection >> newToolCardWithTitle: aString icon: anElement action: aBlock description: aDescriptionString [
	| iconElement labelElement |
	iconElement := anElement margin: (BlInsets bottom: 5).
	labelElement := BrLabel new
			text: aString;
			aptitude: (BrGlamorousLabelAptitude new fontSize: 14).
	^ BrButton new
		constraintsDo: [ :c | 
			c horizontal exact: 120.
			c vertical exact: 120 ];
		margin: (BlInsets
				top: 10
				left: 20
				bottom: 10
				right: 20);
		action: aBlock;
		padding: (BlInsets all: 10);
		label: aDescriptionString;
		aptitude: BrGlamorousButtonExteriorAptitude new
				+ BrGlamorousButtonWithLabelTooltipAptitude2 new
				+ (BrShadowAptitude new
						width: 8;
						offset: 1 @ 1);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
		layout: BlLinearLayout vertical alignCenter;
		addChild: iconElement;
		addChild: labelElement
]

{ #category : #'instance creation' }
GtHomeSection >> newUrlCardWithTitle: aTitle description: aDescription url: aUrl [
	^ self
		newHeaderCardWithTitle: 'www'
		description: aDescription
		size: 200 @ 80
		content: (BlElement new
				constraintsDo: [ :c | 
					c horizontal matchParent.
					c vertical matchParent ];
				layout: BlLinearLayout vertical alignCenter;
				addChild: (BrLabel new
						text: aTitle;
						aptitude: BrGlamorousLabelAptitude);
				addChild: (BrLabel new
						text: aDescription;
						aptitude: (BrGlamorousMetadataLabelAptitude new fontSize: 10)))
		action: [ :card | WebBrowser openOn: aUrl ]
]

{ #category : #accessing }
GtHomeSection >> priority [
	^ priority
]

{ #category : #accessing }
GtHomeSection >> priority: aNumber [
	priority := aNumber
]

{ #category : #accessing }
GtHomeSection >> sectionPaddingLeftInsets [
	^ self spaceGap * 2
]

{ #category : #'instance creation' }
GtHomeSection >> showSpaceWithIcon: anIcon title: aString with: aStencil from: anotherElement [
	anotherElement enqueueTask: [anotherElement fireEvent: BrDropdownHideWish new] asBlTask.
	^ BlSpace new
		icon: anIcon;
		title: aString;
		addChild: aStencil asElement;
		withSceneDriller;
		showFrom: anotherElement
]

{ #category : #'instance creation' }
GtHomeSection >> showSpaceWithTitle: aString with: aStencil from: anotherElement [
	^ BlSpace new
		title: aString;
		addChild: aStencil asElement;
		showFrom: anotherElement
]

{ #category : #accessing }
GtHomeSection >> spaceGap [
	^ 10
]
