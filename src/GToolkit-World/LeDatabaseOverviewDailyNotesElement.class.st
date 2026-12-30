Class {
	#name : #LeDatabaseOverviewDailyNotesElement,
	#superclass : #LeDatabaseElement,
	#instVars : [
		'groupedListElement',
		'updater'
	],
	#category : #'GToolkit-World-Helpers'
}

{ #category : #'private - updating' }
LeDatabaseOverviewDailyNotesElement >> createDailyNoteGroupFor: aDailyNote [
	^ BrGroup new
		stream: aDailyNote children asAsyncStream;
		domainObject: aDailyNote date;
		itemStencil: [ :aNodeType | LeDatabaseOverviewListItemWithSummaryElement new ];
		itemDataBinder: [ :anItemElement :aPage | anItemElement item: aPage ]
]

{ #category : #accessing }
LeDatabaseOverviewDailyNotesElement >> dailyNotes [
	<return: #Collection of: #LeDailyNote>
	^ self database dailyNotesGroup
]

{ #category : #'private - updating' }
LeDatabaseOverviewDailyNotesElement >> dailyNotesGroup [
	<return: #TAsyncStream of: #BrGroup>
	^ self dailyNotes asAsyncStream
		collect: [ :aDailyNote | self createDailyNoteGroupFor: aDailyNote ]
]

{ #category : #initialization }
LeDatabaseOverviewDailyNotesElement >> initialize [
	super initialize.
	self initializeUpdater.
	
	self initializeGroupedListElement.
	self addChild: groupedListElement as: #group.

	self matchParent.
	self padding: (BlInsets all: 0)
]

{ #category : #initialization }
LeDatabaseOverviewDailyNotesElement >> initializeGroupedListElement [
	groupedListElement := BrGroupedList new
			padding: (BlInsets
					top: 3
					right: 5
					bottom: 3
					left: 3);
			headerElementStencil: [ BrLabel new
					beSmallSize;
					aptitude: (BrGlamorousLabelAptitude new foreground: Color gray);
					hMatchParent;
					vFitContent;
					margin: (BlInsets top: 5 left: 0) ];
			headerDataBinder: [ :aLabelElement :aGroup | aLabelElement text: aGroup domainObject asString ];
			when: BrSelectionDoubleClicked
				do: [ :anEvent | 
					anEvent selection
						ifNotEmpty: [ :theIndices | 
							| selectedObject |
							selectedObject := anEvent currentTarget viewModel
									entityAt: theIndices first.
							BlSpace
								spawnPage: selectedObject itemObject
								from: anEvent currentTarget ] ];
			matchParent;
			groups: #()
]

{ #category : #initialization }
LeDatabaseOverviewDailyNotesElement >> initializeUpdater [
	updater := BrElementUpdater new
			element: self selector: #updateElement;
			postponedDuration: 300 milliSeconds
]

{ #category : #'api - ui model' }
LeDatabaseOverviewDailyNotesElement >> onContentUIModelChanged [
	super onContentUIModelChanged.

	self updateElement
]

{ #category : #'event handling' }
LeDatabaseOverviewDailyNotesElement >> onDailyNotesChanged: anAnnouncement [
	updater ifNil: [ ^ self ].
	updater requestUpdate
]

{ #category : #'private - subscriptions' }
LeDatabaseOverviewDailyNotesElement >> subscribeToContent [
	"Subclasses can subscribe to what they are interested in.
	All subscriptions to the model should be weak.
	Announcements may happen in a non-UI process."

	super subscribeToContent.
	self flag: LeContentChangeSubscriber.
	self database weak
		when: LeDatabasePageAdded send: #onDailyNotesChanged: to: self;
		when: LeDatabasePageRemoved send: #onDailyNotesChanged: to: self.
]

{ #category : #'private - subscriptions' }
LeDatabaseOverviewDailyNotesElement >> unsubscribeFromContent [
	super unsubscribeFromContent.
	self database unsubscribe: self
]

{ #category : #'private - updating' }
LeDatabaseOverviewDailyNotesElement >> updateElement [
	self updateGroupedListElement
]

{ #category : #'private - updating' }
LeDatabaseOverviewDailyNotesElement >> updateGroupedListElement [
	groupedListElement stream: self dailyNotesGroup
]
