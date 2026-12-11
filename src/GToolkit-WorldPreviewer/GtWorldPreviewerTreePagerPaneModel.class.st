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

{ #category : #private }
GtWorldPreviewerTreePagerPaneModel >> scrollToPane: aPane [
	^ treePager smoothScrollToColumn: aPane constraints horizontalTreeFlow depth
]

{ #category : #'api - actions' }
GtWorldPreviewerTreePagerPaneModel >> select [
	^ self selectPaneThenDo: [ :aPane | self scrollToPane: aPane ]
]

{ #category : #accessing }
GtWorldPreviewerTreePagerPaneModel >> selectAtNormalSizeThenDo: aBlock [
	^ self
		selectPaneThenDo: [ :aPane | 
			aPane minimize.
			self scrollToPane: aPane.
			aPane realToolElementDo: [ :aTool | aBlock cull: aTool ] ]
]

{ #category : #private }
GtWorldPreviewerTreePagerPaneModel >> selectPaneThenDo: aBlock [
	tabModelWithSpace select.
	self currentPaneElement ifNotNil: [ :aPane | ^ aBlock value: aPane ].
	paneModel previousLink
		ifNotNil: [ :aLink | 
			aLink withAllPreviousLinks
				reverseDo: [ :eachLink | eachLink isSpawned ifFalse: [ eachLink expand ] ] ].
	BlTaskAction
		enqueueElement: treePager
		action: [ self currentPaneElement ifNotNil: aBlock ]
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
