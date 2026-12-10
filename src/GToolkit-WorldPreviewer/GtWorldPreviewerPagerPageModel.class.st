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
	self
		toolElementDo: [ :anElement | 
			(self
				tool: anElement phlow entity
				representsObject: anObject
				matching: aBlock) ifTrue: [ ^ true ].
			anElement phlow toolViewModel
				ifNotNil: [ :aViewModel | 
					(aViewModel isKindOf: GtPhlowToolCompositeViewModel)
						ifTrue: [ aViewModel tabGroup tabs
								do: [ :aTab | 
									aTab
										widgetDo: [ :aTabWidget | 
											(self
												tool: aTabWidget phlow entity
												representsObject: anObject
												matching: aBlock) ifTrue: [ ^ true ] ] ] ].
					(aBlock isNil and: [ aViewModel object == anObject ]) ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : #accessing }
GtWorldPreviewerPagerPageModel >> select [
	| index |
	index := pager pages identityIndexOf: page.
	index = 0 ifTrue: [ ^ self ].
	tabModelWithSpace select.
	pager scrollTo: index
]

{ #category : #private }
GtWorldPreviewerPagerPageModel >> tool: aTool representsObject: anObject matching: aBlock [
	^ (aTool isKindOf: GtPhlowAbstractTool)
		and: [ aTool object == anObject
				and: [ aBlock ifNil: [ true ] ifNotNil: [ aBlock value: aTool ] ] ]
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
