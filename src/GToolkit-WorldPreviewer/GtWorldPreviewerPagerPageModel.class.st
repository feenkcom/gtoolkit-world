Class {
	#name : #GtWorldPreviewerPagerPageModel,
	#superclass : #Object,
	#traits : 'TGtWorldWithTabModelWithSpace',
	#classTraits : 'TGtWorldWithTabModelWithSpace classTrait',
	#instVars : [
		'page',
		'pageIndex',
		'pager'
	],
	#category : #'GToolkit-WorldPreviewer-Model'
}

{ #category : #converting }
GtWorldPreviewerPagerPageModel >> asElement [
	^ (self asElementScaled: 0.3)
]

{ #category : #converting }
GtWorldPreviewerPagerPageModel >> asElementScaled: aScale [
	^ GtWorldPreviewerPagerPageElement new
		withStyling;
		previewScale: aScale;
		pagerPageModel: self
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> gtPreviewFor: aView [
	<gtView>
	^ aView forward 
		title: 'Preview';
		object: [ page widget ];
		view: #gtPreviewFor:
]

{ #category : #testing }
GtWorldPreviewerPagerPageModel >> matchesTool: aBlock [
	^ self matchesTool: aBlock orViewModel: [ :aViewModel | false ]
]

{ #category : #private }
GtWorldPreviewerPagerPageModel >> matchesTool: aToolBlock orViewModel: aViewModelBlock [
	| matches |
	matches := [ :aTool | (aTool isKindOf: GtPhlowAbstractTool) and: [ aToolBlock value: aTool ] ].
	self
		toolElementDo: [ :anElement | 
			(matches value: anElement phlow entity) ifTrue: [ ^ true ].
			anElement phlow toolViewModel
				ifNotNil: [ :aViewModel | 
					(aViewModel isKindOf: GtPhlowToolCompositeViewModel)
						ifTrue: [ aViewModel tabGroup tabs
								do: [ :aTab | 
									aTab
										widgetDo: [ :aTabWidget | (matches value: aTabWidget phlow entity) ifTrue: [ ^ true ] ] ] ].
					(aViewModelBlock value: aViewModel) ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> page [ 
	^ page
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> page: aPage [ 
	page := aPage
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> pageElement [
	^ page widget
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> pageIndex [
	^ pageIndex
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> pageIndex: index [ 
	pageIndex := index
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> pager: aPager [ 
	pager := aPager.
]

{ #category : #testing }
GtWorldPreviewerPagerPageModel >> representsObject: anObject matchingTool: aBlock [
	^ self
		matchesTool: [ :aTool | 
			aTool object == anObject
				and: [ aBlock ifNil: [ true ] ifNotNil: [ aBlock value: aTool ] ] ]
		orViewModel: [ :aViewModel | aBlock isNil and: [ aViewModel object == anObject ] ]
]

{ #category : #private }
GtWorldPreviewerPagerPageModel >> restoreMaximizedPage [
	| content holder overlay |
	content := page contentElement.
	content ifNil: [ ^ self ].
	holder := content parent.
	holder ifNil: [ ^ self ].
	overlay := holder parent.
	((pager children identityIncludes: overlay)
		and: [ overlay id = GtPagerMaximizedPageElementId asBlocElementId ])
		ifFalse: [ ^ self ].
	holder children
		detect: [ :anElement | 
			anElement ~~ content
				and: [ (anElement isKindOf: BrButton) and: [ anElement action isNotNil ] ] ]
		ifFound: [ :aButton | aButton action value ]
		ifNone: [  ]
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> select [
	self selectPageThenDo: [ :index | pager scrollTo: index ]
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> selectAtNormalSizeThenDo: aBlock [
	self
		selectPageThenDo: [ :index | 
			self restoreMaximizedPage.
			pager scrollTo: index.
			self toolElementDo: [ :aTool | aBlock cull: aTool ] ]
]

{ #category : #private }
GtWorldPreviewerPagerPageModel >> selectPageThenDo: aBlock [
	| index |
	index := pager pages identityIndexOf: page.
	index = 0 ifTrue: [ ^ self ].
	tabModelWithSpace select.
	aBlock value: index
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> toolElementDo: aBlock [
	| anElement |
	anElement := page contentElement.
	(anElement isKindOf: GtPagerWrapperElement)
		ifTrue: [ anElement hasTool ifFalse: [ ^ self ].
			anElement := anElement tool ].
	anElement ifNotNil: aBlock
]
