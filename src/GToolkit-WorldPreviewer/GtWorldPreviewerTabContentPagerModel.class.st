Class {
	#name : #GtWorldPreviewerTabContentPagerModel,
	#superclass : #GtWorldPreviewerTabContentModel,
	#instVars : [
		'pagerElement'
	],
	#category : #'GToolkit-WorldPreviewer-Model'
}

{ #category : #'api - converting' }
GtWorldPreviewerTabContentPagerModel >> asElement [
	<return: #BlElement>
	^ GtWorldPreviewerTabContentPagerElement new tabContentModel: self
]

{ #category : #'api - exporting' }
GtWorldPreviewerTabContentPagerModel >> computeScreenshot [
	<return: #FileReference>
	| screenshot |
	screenshot := BrHorizontalPane new fitContent
			cellSpacing: 20;
			background: Color white.
	self pagerPagePreviews
		do: [ :each | 
			screenshot
				addChild: ((each asElementScaled: 1)
						margin: (BlInsets all: 20);
						addAptitude: BrShadowAptitude new beLarge) ].
	^ (BlScripter new
		maxPulseElapsedTime: 30 seconds;
		element: screenshot) element exportAsPNG
]

{ #category : #views }
GtWorldPreviewerTabContentPagerModel >> gtLiveFor: aView [
	<gtView>
	^ aView explicit
		title: 'Live';
		stencil: [ self asElement ]
]

{ #category : #views }
GtWorldPreviewerTabContentPagerModel >> gtPagePreviewsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Page previews';
		priority: 10;
		items: [ self pagerPagePreviews ];
		column: 'Value' text: [ :each | each gtDisplayString ];
		column: 'Page index' text: [:each | each pageIndex ]
]

{ #category : #accessing }
GtWorldPreviewerTabContentPagerModel >> pagerElement [
	^ pagerElement
]

{ #category : #accessing }
GtWorldPreviewerTabContentPagerModel >> pagerElement: anElement [
	pagerElement := anElement
]

{ #category : #'api - items' }
GtWorldPreviewerTabContentPagerModel >> pagerPagePreviews [
	^ self pagerElement pages
		collectWithIndex: [ :each :index | 
			GtWorldPreviewerPagerPageModel new
				page: each;
				tabModelWithSpace: tabModelWithSpace;
				pager: self pagerElement;
				pageIndex: index ]
]

{ #category : #accessing }
GtWorldPreviewerTabContentPagerModel >> paneForObject: anObject matchingTool: aBlock [
	^ self pagerPagePreviews
		detect: [ :aPage | aPage representsObject: anObject matchingTool: aBlock ]
		ifNone: [ nil ]
]

{ #category : #accessing }
GtWorldPreviewerTabContentPagerModel >> paneMatchingTool: aBlock [
	^ self pagerPagePreviews
		detect: [ :aPage | aPage matchesTool: aBlock ]
		ifNone: [ nil ]
]
