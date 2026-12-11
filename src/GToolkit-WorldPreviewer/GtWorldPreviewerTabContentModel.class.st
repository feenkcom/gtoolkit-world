Class {
	#name : #GtWorldPreviewerTabContentModel,
	#superclass : #Object,
	#traits : 'TGtWorldWithTabModelWithSpace',
	#classTraits : 'TGtWorldWithTabModelWithSpace classTrait',
	#category : #'GToolkit-WorldPreviewer-Model'
}

{ #category : #'api - converting' }
GtWorldPreviewerTabContentModel >> asElement [
	<return: #BlElement>
	^ self subclassResponsibility
]

{ #category : #'api - exporting' }
GtWorldPreviewerTabContentModel >> computeScreenshot [
	self subclassResponsibility
]

{ #category : #accessing }
GtWorldPreviewerTabContentModel >> paneForObject: anObject matchingTool: aBlock [
	^ nil
]

{ #category : #accessing }
GtWorldPreviewerTabContentModel >> paneMatchingTool: aBlock [
	^ nil
]
