Class {
	#name : #GtWorldPreviewerTabContentTreePagerModel,
	#superclass : #GtWorldPreviewerTabContentModel,
	#instVars : [
		'treePagerElement'
	],
	#category : #'GToolkit-WorldPreviewer-Model'
}

{ #category : #'api - converting' }
GtWorldPreviewerTabContentTreePagerModel >> asElement [
	<return: #BlElement>
	^ GtWorldPreviewerTabContentTreePagerElement new
		treePagerPaneElementClass: GtWorldPreviewerTreePagerPaneWithLabelElement;
		tabContentModel: self
]

{ #category : #'api - exporting' }
GtWorldPreviewerTabContentTreePagerModel >> computeScreenshot [
	<return: #FileReference>
	| screenshot scripter element |
	screenshot := GtWorldPreviewerTabContentTreePagerElement new
			treePagerPaneElementClass: GtWorldPreviewerTreePagerPaneElement;
			background: Color white;
			fitContent;
			previewScale: 1.0;
			tabContentModel: self.

	scripter := BlScripter new
			maxPulseElapsedTime: 30 seconds;
			element: screenshot.
	
	element := scripter element.
	^ BlExporter png element: element; scaled: 2; export
]

{ #category : #accessing }
GtWorldPreviewerTabContentTreePagerModel >> paneForObject: anObject matchingTool: aBlock [
	^ self
		paneMatchingTool: [ :aTool | 
			aTool object == anObject
				and: [ aBlock ifNil: [ true ] ifNotNil: [ aBlock value: aTool ] ] ]
]

{ #category : #accessing }
GtWorldPreviewerTabContentTreePagerModel >> paneMatchingTool: aBlock [
	| matches paneModel |
	matches := [ :aPaneModel | aPaneModel phlowTool ifNil: [ false ] ifNotNil: aBlock ].
	treePagerElement
		childrenNodesDo: [ :aPane | 
			(matches value: aPane paneModel)
				ifTrue: [ ^ self targetForPaneModel: aPane paneModel ] ].
	paneModel := treePagerElement pagerModel
			detectPaneModel: matches
			ifNone: [ ^ nil ].
	^ self targetForPaneModel: paneModel
]

{ #category : #private }
GtWorldPreviewerTabContentTreePagerModel >> targetForPaneModel: aPaneModel [
	^ GtWorldPreviewerTreePagerPaneModel new
		tabModelWithSpace: self tabModelWithSpace;
		treePager: treePagerElement;
		paneModel: aPaneModel;
		paneElement: (treePagerElement
				childNodeForPaneModel: aPaneModel
				ifFound: #yourself
				ifNone: [ nil ]);
		yourself
]

{ #category : #accessing }
GtWorldPreviewerTabContentTreePagerModel >> treePagerElement [
	^ treePagerElement
]

{ #category : #accessing }
GtWorldPreviewerTabContentTreePagerModel >> treePagerElement: anObject [
	treePagerElement := anObject
]
