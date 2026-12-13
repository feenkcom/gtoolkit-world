"
I exemplify {{gtClass:GtWorldTabElement}}.

"
Class {
	#name : #GtWorldTabElementExamples,
	#superclass : #Object,
	#category : #'GToolkit-World-Examples'
}

{ #category : #asserting }
GtWorldTabElementExamples >> assertLowerCornersOnTab: aTab [
	| aGeometry geometryBounds tabBounds yNearBase aTopCornerInset |
	aGeometry := aTab geometry.
	self assert: aGeometry class equals: BrGlamorousSpaceTabGeometry.
	self
		assert: aGeometry topRadius
		equals: BrGlamorousSpaceTabGeometryAptitude topRadius.
	self
		assert: aGeometry bottomRadius
		equals: BrGlamorousSpaceTabGeometryAptitude bottomRadius.
	geometryBounds := aTab geometryBoundsInSpace.
	tabBounds := aTab bounds inSpace.
	self
		assert: (geometryBounds left + aGeometry effectiveBottomRadius
				closeTo: tabBounds left
				precision: 0.01).
	self
		assert: (geometryBounds right - aGeometry effectiveBottomRadius
				closeTo: tabBounds right
				precision: 0.01).
	self assert: (geometryBounds top closeTo: tabBounds top precision: 0.01).
	self assert: (geometryBounds bottom closeTo: tabBounds bottom precision: 0.01).

	yNearBase := aTab height - 1.
	self assert: (aTab containsPoint: -1 @ yNearBase) not.
	self assert: (aTab containsPoint: (aTab width + 1) @ yNearBase) not.
	self assert: (aTab containsPoint: 1 @ yNearBase).
	self assert: (aTab containsPoint: (aTab width - 1) @ yNearBase).
	aTopCornerInset := aGeometry effectiveTopRadius / 8.0.
	aTopCornerInset isZero
		ifFalse: [ self assert: (aTab containsPoint: aTopCornerInset asPoint) not.
			self
				assert: (aTab containsPoint: (aTab width - aTopCornerInset) @ aTopCornerInset) not ]
]

{ #category : #'examples - by scripter' }
GtWorldTabElementExamples >> showSpaceSelectScripter [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := BlScripter new.
	aScripter element: GtWorldTabElement new.

	^ aScripter
]

{ #category : #'examples - by scripter' }
GtWorldTabElementExamples >> showSpaceSelectScripter_01_addSpace [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self showSpaceSelectScripter.
	aScripter
		doStep: [ :s | 
			s
				label: 'Show space selected by default';
				action: [ :anActionScripter | 
					anActionScripter element
						showSpace: (BlSpace new
								title: 'Tab 1';
								in: [ :aSpace | anActionScripter model: aSpace id ];
								rootDo: [ :aRoot | aRoot background: Color white ])
						select: true ];
				onScripter ].

	^ aScripter
]

{ #category : #'examples - by scripter' }
GtWorldTabElementExamples >> showSpaceSelectScripter_02_moveMouseOverSpaceCloseButton [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self showSpaceSelectScripter_01_addSpace.

	aScripter mouseMove
		by: 10 @ 10;
		play.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Move mouse over the close button';
				id: (GtWorldTabElement tabNameForSpaceId: aScripter model);
				id: GtWorldTabElement spaceCloseButtonName ].

	^ aScripter
]

{ #category : #'examples - by scripter' }
GtWorldTabElementExamples >> showSpaceSelectScripter_03_clickSpaceCloseButton [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self showSpaceSelectScripter_02_moveMouseOverSpaceCloseButton.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Mouse click the close button';
				id: (GtWorldTabElement tabNameForSpaceId: aScripter model);
				id: GtWorldTabElement spaceCloseButtonName ].

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check that there is no more space tab';
				value: [ :theTabGroup | theTabGroup tabs size ] equals: 1;
				onChildFromMessage: #tabs ].

	^ aScripter
]

{ #category : #'examples - by scripter' }
GtWorldTabElementExamples >> showSpaceSelectScripter_04_checkSpaceGarbageCollected [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self showSpaceSelectScripter_03_clickSpaceCloseButton.
	aScripter
		doStep: [ :s | 
			s
				label: 'Clear scripter events and garbage collect';
				action: [ :_ | 
					aScripter events removeAll.
					Smalltalk garbageCollect.
					Smalltalk garbageCollect ] ].

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check that there is no space with the stored id';
				value: [ :aStepScripter | BlSpace spaceWithId: aStepScripter model do: #yourself ]
					equals: nil;
				onScripter ].

	^ aScripter
]

{ #category : #examples }
GtWorldTabElementExamples >> showSpaceSelectScripter_roundLowerCorners [
	<gtExample>
	<return: #BlScripter>
	| aScripter aTabGroup aSpaceTab aHomeTab aScrollTabbar anInitialLeft |
	aScripter := self showSpaceSelectScripter_01_addSpace.
	aScripter extent: 240 @ 200.
	aTabGroup := aScripter element tabs.
	aHomeTab := aTabGroup tabs first widget.
	aSpaceTab := aScripter element
			childWithId: (GtWorldTabElement tabNameForSpaceId: aScripter model).
	aScrollTabbar := aTabGroup childWithId: #scrolltabbar.
	self assertLowerCornersOnTab: aSpaceTab.
	self assert: aSpaceTab background isTransparent not.

	aScripter
		doStep: [ :s | 
			s
				label: 'Select Home beside two space tabs';
				action: [ :anActionScripter | 
					anActionScripter element
						showSpace: (BlSpace new title: 'Another world tab with a longer title')
						select: false.
					aHomeTab select ];
				onScripter ].
	self assertLowerCornersOnTab: aHomeTab.
	self
		assert: aHomeTab geometryBoundsInSpace left >= aScrollTabbar bounds inSpace left.
	self assert: aHomeTab background isTransparent not.
	self assert: aSpaceTab background isTransparent.

	aScripter
		doStep: [ :s | 
			s
				label: 'Select the first space tab';
				action: [ :anActionScripter | aSpaceTab select ];
				onScripter ].
	anInitialLeft := aSpaceTab bounds inSpace left.

	aScripter
		doStep: [ :s | 
			s
				label: 'Scroll the selected tab horizontally';
				action: [ :anActionScripter | self assert: (aScrollTabbar scrollBy: 24 @ 0) ];
				onScripter ].
	self assert: aSpaceTab bounds inSpace left < anInitialLeft.
	self assertLowerCornersOnTab: aSpaceTab.

	aScripter
		doStep: [ :s | 
			s
				label: 'Move the selected tab after its neighbor';
				action: [ :anActionScripter | 
					aScrollTabbar scrollBy: -24 @ 0.
					aTabGroup moveTab: aSpaceTab at: 3 ];
				onScripter ].
	self assert: aSpaceTab bounds inSpace left > anInitialLeft.
	self assertLowerCornersOnTab: aSpaceTab.
	aScripter
		doStep: [ :s | 
			s
				label: 'Reveal the selected tab at the right edge';
				action: [ :anActionScripter | self assert: (aScrollTabbar scrollBy: aScrollTabbar width @ 0) ];
				onScripter ].
	self
		assert: aSpaceTab geometryBoundsInSpace right <= aScrollTabbar bounds inSpace right.
	^ aScripter
]

{ #category : #examples }
GtWorldTabElementExamples >> showSpaceSelectScripter_roundLowerCornersOnHover [
	<gtExample>
	<return: #BlScripter>
	| aScripter aTabGroup aSelectedTab anInactiveTab selectedBackground |
	aScripter := self showSpaceSelectScripter_01_addSpace.
	aScripter
		doStep: [ :s | 
			s
				label: 'Open a space tab without selecting it';
				action: [ :anActionScripter | anActionScripter element showSpace: (BlSpace new title: 'Tab 2') select: false ];
				onScripter ].
	aTabGroup := aScripter element tabs.
	aSelectedTab := aTabGroup viewModel selectedTab widget.
	anInactiveTab := aTabGroup tabs last widget.
	selectedBackground := aSelectedTab background.
	self assert: selectedBackground isTransparent not.
	self assert: anInactiveTab background isTransparent.
	self assertLowerCornersOnTab: anInactiveTab.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover over the inactive space tab';
				id: anInactiveTab id ].
	self assert: anInactiveTab background isTransparent not.
	self assert: aSelectedTab background equals: selectedBackground.
	self assert: aTabGroup viewModel selectedTab widget == aSelectedTab.
	self assertLowerCornersOnTab: anInactiveTab.

	aScripter mouseMove
		to: 100 @ 100;
		play.
	self assert: anInactiveTab background isTransparent.
	self assert: aSelectedTab background equals: selectedBackground.
	^ aScripter
]

{ #category : #'examples - by scripter' }
GtWorldTabElementExamples >> showSpaceSelectScripter_updateToolbarActions [
	<gtExample>
	<return: #BlScripter>
	| aScripter actionsCount updatedActionsCount |
	aScripter := self showSpaceSelectScripter.
	
	actionsCount := (((aScripter element  
		childNamed: #header)
		childNamed: #actionbar) query // BrToolbar) anyOne children size.
	self assert: actionsCount equals: 0.

	aScripter element updateToolbarActions.
	
	updatedActionsCount := (((aScripter element  
		childNamed: #header)
		childNamed: #actionbar) query // BrToolbar) anyOne children size.
	self assert: actionsCount equals: updatedActionsCount.
		
	^ aScripter
]

{ #category : #'examples - show space' }
GtWorldTabElementExamples >> showSpaceSelect_ReleaseSpaceOnSelectedTabCloseAction [
	<gtExample>
	<return: #GtWorldTabElement>
	| aSpace aWorld aTabs |
	aSpace := BlSpace new.
	aWorld := GtWorldTabElement new.
	aWorld showSpace: aSpace select: true.
	aTabs := aWorld tabs.
	aTabs viewModel removeTab: (aTabs viewModel tabs at: 2).
	aSpace := aSpace asWeakReference.
	2 timesRepeat: [ Smalltalk garbageCollect ].
	self assert: (aSpace at: 1) equals: nil.
	^ aWorld
]

{ #category : #'examples - show space' }
GtWorldTabElementExamples >> showSpaceSelect_ReleaseSpaceOnUnselectedTabCloseAction [
	<gtExample>
	<return: #GtWorldTabElement>
	| aSpace aWorld aTabs |
	aSpace := BlSpace new.
	aWorld := GtWorldTabElement new.
	aWorld showSpace: aSpace select: false.
	aTabs := aWorld tabs.
	aTabs viewModel removeTab: (aTabs viewModel tabs at: 2).
	aSpace := aSpace asWeakReference.
	2 timesRepeat: [ Smalltalk garbageCollect ].
	self assert: (aSpace at: 1) equals: nil.
	^ aWorld
]
