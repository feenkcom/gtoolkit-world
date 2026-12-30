Class {
	#name : #LeDatabaseOverviewTableOfContentsElement,
	#superclass : #LeDatabaseElement,
	#instVars : [
		'updater',
		'treeElement',
		'tocPage'
	],
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
LeDatabaseOverviewTableOfContentsElement >> initialize [
	super initialize.
	self initializeUpdater.
	
	self initializeTreeElement.
	self addChild: treeElement as: #toc.

	self matchParent.
	self padding: (BlInsets all: 5)
]

{ #category : #accessing }
LeDatabaseOverviewTableOfContentsElement >> initializeTreeElement [
	treeElement := BrSimpleTree new.
	treeElement
		padding: (BlInsets all: 5);
		nodeStencil: [ LeDatabaseOverviewListItemElement new ];
		nodeDataBinder: [ :aLabel :aNode | aLabel item: aNode ];
		when: BrSelectionDoubleClicked
			do: [ :e | 
				e selection
					ifNotEmpty: [ :theIndices | 
						| selectedObject |
						selectedObject := e currentTarget viewModel itemAt: theIndices first.

						selectedObject value isForPage
							ifTrue: [ self spawnPage: selectedObject value page from: e currentTarget ] ] ].

	^ treeElement
]

{ #category : #accessing }
LeDatabaseOverviewTableOfContentsElement >> initializeUpdater [
	updater := BrElementUpdater new
			element: self selector: #updateElement;
			postponedDuration: 300 milliSeconds
]

{ #category : #'api - ui model' }
LeDatabaseOverviewTableOfContentsElement >> onContentUIModelChanged [
	super onContentUIModelChanged.

	self onTableOfContentsPageUUIDChanged.
	self updateElement
]

{ #category : #'event handling' }
LeDatabaseOverviewTableOfContentsElement >> onTableOfContentsChanged: anAnnouncement [
	updater ifNil: [ ^ self ].
	updater requestUpdate
]

{ #category : #'event handling' }
LeDatabaseOverviewTableOfContentsElement >> onTableOfContentsPageUUIDChanged [
	| aNewPage |
	aNewPage := self tableOfContents.
	aNewPage == tocPage ifTrue: [ ^ self ].
	
	tocPage ifNotNil: [ :aPage | self unsubcribeFromTocPage ].
	tocPage := aNewPage.
	
	tocPage ifNil: [ ^ self ].
	self subscribeToTocPage.
]

{ #category : #'event handling' }
LeDatabaseOverviewTableOfContentsElement >> onTableOfContentsPageUUIDChanged: anAnnouncement [
	BlTaskAction
		enqueueElement: self
		action: [ 
			self onTableOfContentsPageUUIDChanged.
			self onTableOfContentsChanged: anAnnouncement ]
]

{ #category : #'event handling' }
LeDatabaseOverviewTableOfContentsElement >> spawnPage: aPage from: aButton [
	"If we are in a pager, spawn the page in the current phlow, else create a new pager."

	^ BlSpace spawnPage: aPage from: aButton
]

{ #category : #'private - subscriptions' }
LeDatabaseOverviewTableOfContentsElement >> subscribeToContent [
	"Subclasses can subscribe to what they are interested in.
	All subscriptions to the model should be weak.
	Announcements may happen in a non-UI process."

	super subscribeToContent.
	self database weak
		when: LePageTitleChanged send: #onTableOfContentsChanged: to: self;
		when: LeDatabaseTableOfContentsUUIDChanged send: #onTableOfContentsPageUUIDChanged: to: self
]

{ #category : #'private - subscriptions' }
LeDatabaseOverviewTableOfContentsElement >> subscribeToTocPage [
	tocPage weak
		when: LeContentTreeChanged send: #onTableOfContentsChanged: to: self;
		when: LeSnippetContentChanged send: #onTableOfContentsChanged: to: self
]

{ #category : #accessing }
LeDatabaseOverviewTableOfContentsElement >> tableOfContentsNodes [
	^ self database tableOfContentsNodes
]

{ #category : #'private - subscriptions' }
LeDatabaseOverviewTableOfContentsElement >> unsubcribeFromTocPage [
	tocPage unsubscribe: self
]

{ #category : #'private - subscriptions' }
LeDatabaseOverviewTableOfContentsElement >> unsubscribeFromContent [
	super unsubscribeFromContent.
	self database unsubscribe: self
]

{ #category : #'private - updating' }
LeDatabaseOverviewTableOfContentsElement >> updateElement [
	self updateTreeElement
]

{ #category : #'private - updating' }
LeDatabaseOverviewTableOfContentsElement >> updateTreeElement [
	treeElement
		items: self tableOfContentsNodes lazy: #children;
		expandUpTo: 1
]
