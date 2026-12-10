Class {
	#name : #GtWorldPreviewerTreePagerPaneModel,
	#superclass : #Object,
	#traits : 'TGtWorldWithTabModelWithSpace',
	#classTraits : 'TGtWorldWithTabModelWithSpace classTrait',
	#instVars : [
		'treePager',
		'paneElement',
		'paneModel'
	],
	#category : #'GToolkit-WorldPreviewer-Model'
}

{ #category : #'api - converting' }
GtWorldPreviewerTreePagerPaneModel >> asElement [
	^ (self asElementScaled: 0.3)
]

{ #category : #'api - converting' }
GtWorldPreviewerTreePagerPaneModel >> asElementScaled: aScale [
	^ GtWorldPreviewerTreePagerPaneElement new
		withStyling;
		previewScale: aScale;
		treePagerPaneModel: self
]

{ #category : #accessing }
GtWorldPreviewerTreePagerPaneModel >> currentPaneElement [
	^ treePager
		childNodeForPaneModel: paneModel
		ifFound: [ :anElement | paneElement := anElement ]
		ifNone: [ nil ]
]

{ #category : #accessing }
GtWorldPreviewerTreePagerPaneModel >> paneElement [
	^ paneElement
]

{ #category : #accessing }
GtWorldPreviewerTreePagerPaneModel >> paneElement: anObject [
	paneElement := anObject
]

{ #category : #accessing }
GtWorldPreviewerTreePagerPaneModel >> paneModel [
	^ paneModel
]

{ #category : #accessing }
GtWorldPreviewerTreePagerPaneModel >> paneModel: anObject [
	paneModel := anObject
]

{ #category : #'api - actions' }
GtWorldPreviewerTreePagerPaneModel >> select [
	| link |
	tabModelWithSpace select.
	self currentPaneElement
		ifNotNil: [ :anElement | ^ treePager smoothScrollToColumn: anElement constraints horizontalTreeFlow depth ].
	link := paneModel previousLink.
	(link isKindOf: GtTreePagerLinkModel)
		ifTrue: [ link withAllPreviousLinks
				reverseDo: [ :eachLink | 
					((eachLink isKindOf: GtTreePagerLinkModel) and: [ eachLink isSpawned not ])
						ifTrue: [ eachLink expand ] ] ].
	BlTaskAction
		enqueueElement: treePager
		action: [ self currentPaneElement
				ifNotNil: [ :anElement | treePager smoothScrollToColumn: anElement constraints horizontalTreeFlow depth ] ]
]

{ #category : #accessing }
GtWorldPreviewerTreePagerPaneModel >> toolElementDo: aBlock [
	self currentPaneElement
		ifNotNil: [ :anElement | ^ anElement realToolElementDo: aBlock ].
	BlTaskAction
		enqueueElement: treePager
		action: [ self currentPaneElement
				ifNotNil: [ :anElement | anElement realToolElementDo: aBlock ] ]
]

{ #category : #accessing }
GtWorldPreviewerTreePagerPaneModel >> treePager [
	<return: #GtTreePagerFlowPanesElement>
	^ treePager
]

{ #category : #accessing }
GtWorldPreviewerTreePagerPaneModel >> treePager: aTreePagerElement [
	treePager := aTreePagerElement
]
