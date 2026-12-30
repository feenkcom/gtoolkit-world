Class {
	#name : #LeDatabaseOverviewBaseCard,
	#superclass : #GtHomeCard,
	#instVars : [
		'databaseFinder',
		'pageFinder'
	],
	#category : #'GToolkit-World-Sections'
}

{ #category : #private }
LeDatabaseOverviewBaseCard >> createDailyNoteGroupFor: aDailyNote [
	^ BrGroup new
		stream: aDailyNote children asAsyncStream;
		domainObject: aDailyNote date;
		itemStencil: [ :aNodeType | 
			LePageTitleAndSummaryElement new
				hMatchParent;
				vFitContent;
				addAptitude: LeDatabaseOverviewListItemAptitude;
				margin: (BlInsets all: 0) ];
		itemDataBinder: [ :anItemElement :aPage | 
			anItemElement contentViewModel: aPage asContentUIModel ]
]

{ #category : #'api - database' }
LeDatabaseOverviewBaseCard >> dailyNotes [
	<return: #Collection of: #LeDailyNote>
	^ self database dailyNotesGroup
]

{ #category : #'private - widgets' }
LeDatabaseOverviewBaseCard >> dailyNotesGroup [
	<return: #TAsyncStream of: #BrGroup>
	^ self dailyNotes asAsyncStream
		collect: [ :aDailyNote | self createDailyNoteGroupFor: aDailyNote ]
]

{ #category : #'api - database' }
LeDatabaseOverviewBaseCard >> database [
	<return: #LeDatabase>
	^ self databaseFinder database
]

{ #category : #'api - database' }
LeDatabaseOverviewBaseCard >> databaseFinder [
	<return: #TLeDatabaseOverviewDatabaseFinder>
	^ databaseFinder
]

{ #category : #'api - database' }
LeDatabaseOverviewBaseCard >> databaseFinder: aFinder [
	databaseFinder := aFinder
]

{ #category : #'api - database' }
LeDatabaseOverviewBaseCard >> databaseName: aLeDatabaseName [
	self
		databaseFinder: (LeDatabaseOverviewNamedDatabaseFinder new databaseName: aLeDatabaseName)
]

{ #category : #'api - database' }
LeDatabaseOverviewBaseCard >> hasTableOfContents [
	<return: #Boolean>
	^ self database tableOfContents isNotNil
]

{ #category : #initialization }
LeDatabaseOverviewBaseCard >> initialize [
	super initialize.
	self primaryKnowledgebase.
	self recentlyEditedPage.
]

{ #category : #'api - page' }
LeDatabaseOverviewBaseCard >> page [
	<return: #LePage or: nil>
	^ self pageFinder pageIn: self database
]

{ #category : #'api - page' }
LeDatabaseOverviewBaseCard >> page: aLePage [
	self pageFinder: (LeDatabaseOverviewExplicitPageFinder new page: aLePage)
]

{ #category : #'api - page' }
LeDatabaseOverviewBaseCard >> pageFinder [
	<return: #TLeDatabaseOverviewPageFinder>
	^ pageFinder
]

{ #category : #'api - page' }
LeDatabaseOverviewBaseCard >> pageFinder: anObject [
	pageFinder := anObject
]

{ #category : #'api - page' }
LeDatabaseOverviewBaseCard >> pageName [
	<return: #String or: nil>
	^ (self pageFinder pageIn: self database) title
]

{ #category : #'api - page' }
LeDatabaseOverviewBaseCard >> pageName: aPageName [
	self pageFinder: (LeDatabaseOverviewNamedPageFinder new pageName: aPageName)
]

{ #category : #'api - database' }
LeDatabaseOverviewBaseCard >> primaryKnowledgebase [
	self databaseFinder: LeDatabaseOverviewPrimaryDatabaseFinder new
]

{ #category : #'api - page' }
LeDatabaseOverviewBaseCard >> recentlyEditedPage [
	self pageFinder: LeDatabaseOverviewRecentlyEditedPageFinder new
]

{ #category : #'api - database' }
LeDatabaseOverviewBaseCard >> tableOfContentsNodes [
	^ self database tableOfContentsNodes
]
