Class {
	#name : #GtLWorldConversationOverviewDropdown,
	#superclass : #BrFrame,
	#instVars : [
		'worldElement',
		'overview',
		'dropdownButton',
		'dropdownHandle',
		'overviewElement',
		'activityUpdater'
	],
	#category : #'GToolkit-World-UI'
}

{ #category : #updating }
GtLWorldConversationOverviewDropdown >> activityBackgroundFor: counts theme: aTheme [
	(counts includes: #inputNeeded)
		ifTrue: [ ^ aTheme status notificationBadgeBackground ].
	(counts includes: #active) ifTrue: [ ^ aTheme status activityBackgroundColor ].
	(counts includes: #ready) ifTrue: [ ^ aTheme status successBackgroundColor ].
	^ BlBackground transparent
]

{ #category : #building }
GtLWorldConversationOverviewDropdown >> dropdownContent [
	overviewElement ifNil: [ overviewElement := self newDropdownContent ].
	^ overviewElement removeFromParent
]

{ #category : #'private - navigation' }
GtLWorldConversationOverviewDropdown >> forwardPopoverSpawn: anEvent [
	anEvent isConsumed ifTrue: [ ^ self ].
	anEvent consumed: true.
	self phlow spawnPreviousEvent: anEvent
]

{ #category : #'private - navigation' }
GtLWorldConversationOverviewDropdown >> hideDropdownAfterSpawn [
	BlTaskAction
		enqueueElement: self
		action: [ dropdownButton dispatchEvent: BrDropdownHideWish new ]
]

{ #category : #initialization }
GtLWorldConversationOverviewDropdown >> initialize [
	super initialize.
	self viewModel: BrWidgetModel new.
	self fitContent.
	dropdownButton := self newDropdownButton
			id: #'world-conversations-button';
			addAptitude: (BrGlamorousWithExplicitDropdownAptitude
					handle: [ self newDropdownHandle ]
					content: [ self dropdownContent ]);
			addAptitude: (BrGlamorousWithExplicitTooltipAptitude content: [ self newActivityTooltip ]);
			yourself.
	self addChild: dropdownButton.
	self addAptitude: (BrLayoutResizerAptitude new anyToFitContent: self).
	activityUpdater := BrElementUpdater new
			element: self selector: #updateActivity;
			postponedDuration: 100 milliseconds.
	self
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | self onGtPhlowObjectToSpawn: anEvent ]
]

{ #category : #initialization }
GtLWorldConversationOverviewDropdown >> initializeForWorldElement: aWorldElement overview: anOverview [
	worldElement := aWorldElement.
	overview := anOverview.
	self updateActivity
]

{ #category : #building }
GtLWorldConversationOverviewDropdown >> newActivityTooltip [
	^ BrLabel new
		aptitude: BrGlamorousLabelAptitude;
		padding: (BlInsets all: 5);
		text: (overview ifNil: [ 'Conversations' ] ifNotNil: [ overview activityTooltip ])
]

{ #category : #building }
GtLWorldConversationOverviewDropdown >> newDropdownButton [
	^ BrButton new
		label: 'Conversations';
		icon: BrGlamorousVectorIcons roundedChat asElement;
		aptitude: BrGlamorousButtonWithIconAptitude - BrGlamorousButtonWithLabelTooltipAptitude2
				- BrGlamorousButtonExteriorAptitude
]

{ #category : #building }
GtLWorldConversationOverviewDropdown >> newDropdownContent [
	^ (GtLConversationOverviewElement forOverview: overview)
		navigationHost: self;
		hExact: 650;
		vExact: 420;
		applyCardSpacing;
		addAptitude: BrGlamorousPopoverResizableAptitude new;
		when: GtPhlowObjectToSpawn
			do: [ :anEvent | self forwardPopoverSpawn: anEvent ];
		yourself
]

{ #category : #building }
GtLWorldConversationOverviewDropdown >> newDropdownHandle [
	dropdownHandle := self newDropdownButton.
	self updateActivity.
	^ dropdownHandle
]

{ #category : #'scene graph' }
GtLWorldConversationOverviewDropdown >> onAddedToSceneGraph [
	super onAddedToSceneGraph.
	overview ifNil: [ ^ self ].
	worldElement announcer weak
		when: GtWorldElementChatRegistryChangedAnnouncement
		send: #onWorldRegistryChanged:
		to: self.
	overview announcer weak
		when: GtLConversationOverviewChanged
		send: #onOverviewChanged:
		to: self.
	overview chatRegistry: worldElement llmChatRegistry.
	self updateActivity
]

{ #category : #'private - events' }
GtLWorldConversationOverviewDropdown >> onGtPhlowObjectToSpawn: anEvent [
	| tool conversationTool |
	anEvent isConsumed ifTrue: [ ^ self ].
	self hideDropdownAfterSpawn.
	tool := anEvent tool.
	conversationTool := tool conversationTool.
	conversationTool ifNil: [ ^ self ].
	anEvent consumed: true.
	GtLConversationOverviewElement
		existingPaneForConversationTool: conversationTool
		inWorld: worldElement
		ifFound: [ :aPane :aMatchedTool | 
			aPane select.
			conversationTool revealInteractionInPane: aPane matchedTool: aMatchedTool.
			^ self ].
	BlSpace new
		withCommonSettings;
		host: worldElement space host;
		addChild: (GtPagerSettings usedPager createWrappedOn: tool);
		withTitleAndIconOfTool: tool;
		showFrom: worldElement
]

{ #category : #'private - updating' }
GtLWorldConversationOverviewDropdown >> onOverviewChanged: anAnnouncement [
	activityUpdater requestUpdate
]

{ #category : #'scene graph' }
GtLWorldConversationOverviewDropdown >> onRemovedFromSceneGraph [
	worldElement ifNotNil: [ worldElement announcer unsubscribe: self ].
	overview ifNotNil: [ overview announcer unsubscribe: self ].
	super onRemovedFromSceneGraph
]

{ #category : #'private - updating' }
GtLWorldConversationOverviewDropdown >> onWorldRegistryChanged: anAnnouncement [
	overview chatRegistry: worldElement llmChatRegistry
]

{ #category : #accessing }
GtLWorldConversationOverviewDropdown >> overview [
	^ overview
]

{ #category : #'private - updating' }
GtLWorldConversationOverviewDropdown >> updateActivity [
	| counts |
	counts := overview ifNil: [ #() ] ifNotNil: [ overview activityCounts ].
	self updateActivityOn: dropdownButton counts: counts.
	dropdownHandle
		ifNotNil: [ self updateActivityOn: dropdownHandle counts: counts ]
]

{ #category : #updating }
GtLWorldConversationOverviewDropdown >> updateActivityOn: aButton counts: counts [
	| icon |
	icon := aButton icon.
	icon background: (self activityBackgroundFor: counts theme: icon theme)
]
