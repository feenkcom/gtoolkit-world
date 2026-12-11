Class {
	#name : #GtWorldPreviewerExamples,
	#superclass : #Object,
	#category : #'GToolkit-World-Examples'
}

{ #category : #examples }
GtWorldPreviewerExamples >> paneLookupFindsSecondPagerWithoutChangingPreview [
	<gtExample>
	| object tool secondPager container scripter tab target revealed |
	object := OrderedCollection with: 42.
	tool := GtPhlowTool default object: object.
	secondPager := GtTreePager createWrappedOn: tool.
	container := BrHorizontalPane new
			matchParent;
			addChild: (GtTreePager createWrappedOn: 'First pager');
			addChild: secondPager;
			yourself.
	scripter := self scripterWithBackgroundPager: container.
	tab := scripter model worldTabs first.
	self assert: (tab tabContent isKindOf: GtWorldPreviewerTabContentSpaceModel).
	target := scripter model
			paneForObject: object
			matchingTool: [ :aTool | aTool == tool ].
	self assert: target paneModel phlowTool == tool.
	self assert: scripter element tabs tabs first isSelected.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ target select.
					target toolElementDo: [ :anElement | revealed := anElement ] ] ].
	scripter pulseUntilReady.
	self assert: scripter element tabs tabs second isSelected.
	self assert: revealed phlow entity == tool.
	^ scripter
]

{ #category : #examples }
GtWorldPreviewerExamples >> paneLookupRestoresMaximizedTreePane [
	<gtExample>
	| object tool scripter target pane originalTool revealed homeTab |
	object := OrderedCollection with: 42.
	tool := GtPhlowTool default object: object.
	scripter := self
			scripterWithBackgroundPager: (GtTreePager createWrappedOn: tool).
	homeTab := scripter element tabs tabs first.
	target := scripter model paneForObject: object.
	pane := target currentPaneElement.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ target select.
					target toolElementDo: [ :anElement | originalTool := anElement ].
					pane maximize ] ].
	self assert: (pane contentElement hasParent: pane) not.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ homeTab select.
					target select ] ].
	self assert: (pane contentElement hasParent: pane) not.
	scripter doStep: [ :aStep | aStep block: [ homeTab select ] ].
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ target
						selectAtNormalSizeThenDo: [ :aTool | 
							self assert: (pane contentElement hasParent: pane).
							revealed := aTool ] ] ].
	self assert: scripter element tabs tabs second isSelected.
	self assert: revealed == originalTool.
	^ scripter
]

{ #category : #examples }
GtWorldPreviewerExamples >> paneLookupRevealsCollapsedTreePane [
	<gtExample>
	| object tool rootPane middlePane leafPane pager scripter target revealed |
	object := OrderedCollection with: 42.
	tool := GtPhlowTool default object: object.
	rootPane := GtTreePagerPaneModel new object: 'Root pane'.
	middlePane := GtTreePagerPaneModel new object: 'Middle pane'.
	leafPane := GtTreePagerPaneModel new phlowTool: tool.
	rootPane spawnPane: middlePane.
	middlePane spawnPane: leafPane.
	leafPane previousLink collapse.
	middlePane previousLink collapse.
	pager := GtTreePager new pagerModel: (GtTreePagerModel new paneModel: rootPane).
	scripter := self scripterWithBackgroundPager: pager.
	self assert: scripter element tabs tabs first isSelected.
	self assert: (scripter model paneForObject: object copy) isNil.
	self
		assert: (scripter model paneForObject: object matchingTool: [ :aTool | false ]) isNil.
	target := scripter model paneMatchingTool: [ :aTool | aTool == tool ].
	self assert: target paneModel == leafPane.
	self assert: target currentPaneElement isNil.
	self assert: scripter element tabs tabs first isSelected.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ target selectAtNormalSizeThenDo: [ :anElement | revealed := anElement ] ] ].
	scripter pulseUntilReady.
	self assert: scripter element tabs tabs second isSelected.
	self assert: target currentPaneElement isNotNil.
	self assert: revealed phlow entity == tool.
	^ scripter
]

{ #category : #examples }
GtWorldPreviewerExamples >> paneLookupSelectsMatchingBackgroundTreePane [
	<gtExample>
	| object matchingTool otherTool scripter matchingTab otherSpace target revealed |
	object := OrderedCollection with: 42.
	matchingTool := GtPhlowCompositeTool new
			addTool: (GtPhlowTool default object: object);
			name: 'Matching tool';
			yourself.
	otherTool := GtPhlowTool default object: object.
	scripter := self
			scripterWithBackgroundPager: (GtTreePager createWrappedOn: matchingTool).
	matchingTab := scripter element tabs tabs second.
	otherSpace := BlScripterSpace new
			title: 'Other tool';
			addChild: (GtTreePager createWrappedOn: otherTool);
			yourself.
	scripter
		doStep: [ :aStep | aStep block: [ scripter element showSpace: otherSpace select: false ] ].
	self
		assert: (scripter model paneForObject: object) paneModel phlowTool == otherTool.
	target := scripter model paneMatchingTool: [ :aTool | aTool == matchingTool ].
	self
		assert: (scripter model
				paneForObject: object
				matchingTool: [ :aTool | aTool == matchingTool ]) paneModel
				== target paneModel.
	self assert: target paneModel phlowTool == matchingTool.
	self assert: scripter element tabs tabs first isSelected.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ target select.
					target toolElementDo: [ :anElement | revealed := anElement ] ] ].
	scripter pulseUntilReady.
	self assert: matchingTab isSelected.
	self assert: revealed phlow entity == matchingTool.
	^ scripter
]

{ #category : #'private - fixtures' }
GtWorldPreviewerExamples >> scripterWithBackgroundPager: aPager [
	| world space |
	world := GtWorldElement new.
	space := BlScripterSpace new
			title: 'Background tool';
			yourself.
	space addChild: aPager.
	world showSpace: space select: false.
	^ BlScripter new
		extent: 1000 @ 650;
		model: (GtWorldPreviewerModel new worldElement: world);
		element: world;
		yourself
]

{ #category : #accessing }
GtWorldPreviewerExamples >> worldElementWithPreviewerHandler [
	<gtExample>
	<return: #GtWorldElement>
	| worldElement |
	worldElement := GtWorldElement new.
	self assert: worldElement children size = 1.
	worldElement addEventHandler: GtWorldPreviewerEventHandler new.
	worldElement fireEvent: GtWorldPreviewerShowWish new.
	self assert: worldElement children size = 2.
	^ worldElement
]

{ #category : #accessing }
GtWorldPreviewerExamples >> worldPreviewerForWorldWithTwoTabs [
	<gtExample>
	<return: #GtWorldPreviewerModel>
	| worldElement scripter |
	worldElement := GtWorldElement new.
	scripter := BlScripter new element: worldElement.
	{42.
		Object}
		do: [ :anObject | 
			| aTool aSpace |
			aTool := anObject gtDefaultInspectorTool.
			aSpace := BlScripterSpace new
					addChild: (GtTreePager createWrappedOn: aTool) maximized;
					withTitleAndIconOfTool: aTool;
					withSceneDriller;
					yourself.
			worldElement showSpace: aSpace select: true ].
	scripter pulseUntilReady.
	^ GtWorldPreviewerModel new worldElement: worldElement
]
