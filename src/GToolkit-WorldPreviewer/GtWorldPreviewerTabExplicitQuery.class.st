Class {
	#name : #GtWorldPreviewerTabExplicitQuery,
	#superclass : #Object,
	#instVars : [
		'queryStencilBuilder',
		'itemModelStencilBuilder'
	],
	#category : #'GToolkit-WorldPreviewer-Model'
}

{ #category : #queries }
GtWorldPreviewerTabExplicitQuery >> elementClass: aClass [
	self queryStencil: [ :aRootElement | aRootElement query // aClass ]
]

{ #category : #private }
GtWorldPreviewerTabExplicitQuery >> elementsForTabModel: aTabModel [
	| anElementQuery |
	anElementQuery := queryStencilBuilder
			rootElement: aTabModel model root;
			build.
	^ anElementQuery ifNil: [ #() ] ifNotNil: [ anElementQuery all ]
]

{ #category : #'as yet unclassified' }
GtWorldPreviewerTabExplicitQuery >> initialize [
	super initialize.
	queryStencilBuilder := GtWorldPreviewerTabQueryStencilBuilder new.
	itemModelStencilBuilder := GtWorldPreviewerTabItemStencilBuilder new
]

{ #category : #queries }
GtWorldPreviewerTabExplicitQuery >> queryStencil: aStencilBuilder [
	queryStencilBuilder := aStencilBuilder
			asStencilBuilder: GtWorldPreviewerTabQueryStencilBuilder
]

{ #category : #queries }
GtWorldPreviewerTabExplicitQuery >> stencil: aStencilBuilder [
	itemModelStencilBuilder := aStencilBuilder
			asStencilBuilder: GtWorldPreviewerTabItemStencilBuilder
]

{ #category : #'api - converting' }
GtWorldPreviewerTabExplicitQuery >> tabItemForTabModel: aTabModel [
	<return: #GtWorldPreviewerTabContentModel or: nil>
	| elements |
	elements := self elementsForTabModel: aTabModel.
	elements size = 1 ifFalse: [ ^ nil ].
	^ self tabItemForTabModel: aTabModel element: elements first
]

{ #category : #private }
GtWorldPreviewerTabExplicitQuery >> tabItemForTabModel: aTabModel element: anElement [
	^ itemModelStencilBuilder
		tabModelWithSpace: aTabModel;
		element: anElement;
		build
]

{ #category : #accessing }
GtWorldPreviewerTabExplicitQuery >> tabItemsForTabModel: aTabModel do: aBlock [
	(self elementsForTabModel: aTabModel)
		do: [ :anElement | (self tabItemForTabModel: aTabModel element: anElement) ifNotNil: aBlock ]
]
