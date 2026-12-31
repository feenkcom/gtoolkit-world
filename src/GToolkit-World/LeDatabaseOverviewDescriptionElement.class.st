Class {
	#name : #LeDatabaseOverviewDescriptionElement,
	#superclass : #LeDatabaseElement,
	#instVars : [
		'descriptionElement',
		'updater',
		'details',
		'isReloading',
		'isUnloaded'
	],
	#category : #'GToolkit-World-Helpers'
}

{ #category : #'api - details' }
LeDatabaseOverviewDescriptionElement >> descriptionText [
	<return: #BlText or: #String>
	^ self details value: self database
]

{ #category : #'api - details' }
LeDatabaseOverviewDescriptionElement >> details [
	^ details ifNil: [ details := [ :aLeDatabase | aLeDatabase databaseName ] ].
]

{ #category : #'api - details' }
LeDatabaseOverviewDescriptionElement >> details: aBlock [
	"Block receives a database instance: [ :aLeDatabase | ].
	The block must return BlText or String instance"

	details := aBlock.
	
	self onDescriptionTextChanged
]

{ #category : #initialization }
LeDatabaseOverviewDescriptionElement >> initialize [
	super initialize.
	isReloading := false.
	isUnloaded := true.
	self initializeUpdater.
	self layout: BlLinearLayout vertical.
	descriptionElement := BrEditor new
			hMatchParent;
			vFitContent;
			preventMeAndChildrenMouseEvents;
			aptitude: BrGlamorousRegularEditorAptitude;
			text: ''.	
	"padding: (BlInsets all: 10);"
	self addChild: descriptionElement as: #'gt-home--lepiter-db-desciption'.

	self hMatchParent.
	self vFitContent.
	self padding: (BlInsets left: 5 right: 5)
]

{ #category : #initialization }
LeDatabaseOverviewDescriptionElement >> initializeUpdater [
	updater := BrElementUpdater new
			element: self selector: #updateElement;
			postponedDuration: 300 milliSeconds
]

{ #category : #'private - updating' }
LeDatabaseOverviewDescriptionElement >> isReloading [
	^ isReloading ifNil: [ false ]
]

{ #category : #'private - updating' }
LeDatabaseOverviewDescriptionElement >> isUnloaded [
	^ isUnloaded ifNil: [ self hasContent not ]
]

{ #category : #'api - ui model' }
LeDatabaseOverviewDescriptionElement >> onContentUIModelChanged [
	isUnloaded := false.
	super onContentUIModelChanged.
	self onDescriptionTextChanged
]

{ #category : #'event handling' }
LeDatabaseOverviewDescriptionElement >> onDatabaseAboutToReload: anAnnouncement [
	isReloading := true.
	updater ifNil: [ ^ self ].
	updater requestUpdate
]

{ #category : #'event handling' }
LeDatabaseOverviewDescriptionElement >> onDatabaseReloaded: anAnnouncement [
	isReloading := false.
	updater ifNil: [ ^ self ].
	updater requestUpdate
]

{ #category : #'event handling' }
LeDatabaseOverviewDescriptionElement >> onDatabaseUnloaded: anAnnouncement [
	isUnloaded := true.
	updater ifNil: [ ^ self ].
	updater requestUpdate
]

{ #category : #'event handling' }
LeDatabaseOverviewDescriptionElement >> onDescriptionTextChanged [
	self assertUIProcess.
	self updateElement
]

{ #category : #'event handling' }
LeDatabaseOverviewDescriptionElement >> onDescriptionTextChanged: anAnnouncement [
	updater ifNil: [ ^ self ].
	updater requestUpdate
]

{ #category : #'private - subscriptions' }
LeDatabaseOverviewDescriptionElement >> subscribeToContent [
	"Subclasses can subscribe to what they are interested in.
	All subscriptions to the model should be weak.
	Announcements may happen in a non-UI process."

	super subscribeToContent.
	self database weak
		when: LeDatabasePageAdded send: #onDescriptionTextChanged: to: self;
		when: LeDatabasePageRemoved send: #onDescriptionTextChanged: to: self;
		when: LeContentTreeAdded send: #onDescriptionTextChanged: to: self;
		when: LeContentTreeRemoved send: #onDescriptionTextChanged: to: self;
		when: LeDatabaseAboutToReload send: #onDatabaseAboutToReload: to: self;
		when: LeDatabaseReloaded send: #onDatabaseReloaded: to: self;
		when: LeLogicalDatabaseAboutToReload send: #onDatabaseAboutToReload: to: self;
		when: LeLogicalDatabaseReloaded send: #onDatabaseReloaded: to: self;
		when: LeDatabaseUnloadAnnouncement send: #onDatabaseUnloaded: to: self.
]

{ #category : #'private - subscriptions' }
LeDatabaseOverviewDescriptionElement >> unsubscribeFromContent [
	super unsubscribeFromContent.
	self database unsubscribe: self
]

{ #category : #'private - updating' }
LeDatabaseOverviewDescriptionElement >> updateDescriptionElement [
	self isUnloaded
		ifTrue: [ 
			descriptionElement text: 'Contents not yet loaded.'.
			descriptionElement aptitude
				foreground: self theme button disabledTextColor.
			^ self ].

	self isReloading
		ifFalse: [ 
			descriptionElement text: self descriptionText.
			descriptionElement aptitude
				foreground: self theme editor defaultTextForeground. ]
		ifTrue: [ 
			descriptionElement text: 'Reloading...'.
			descriptionElement aptitude
				foreground: self theme button disabledTextColor. ]
]

{ #category : #'private - updating' }
LeDatabaseOverviewDescriptionElement >> updateElement [
	self updateDescriptionElement
]
