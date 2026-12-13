Class {
	#name : #GtLWorldConversationOverviewDropdownExamples,
	#superclass : #Object,
	#category : #'GToolkit-World-Examples'
}

{ #category : #asserting }
GtLWorldConversationOverviewDropdownExamples >> assertActivityIn: aScripter states: someStates [
	| theme expected |
	theme := aScripter element theme.
	expected := Color transparent.
	(someStates includes: #ready)
		ifTrue: [ expected := GtLACPSessionReadyState new badgeColorIn: theme status ].
	(someStates includes: #active)
		ifTrue: [ expected := theme status activityBackgroundColor ].
	(someStates includes: #inputNeeded)
		ifTrue: [ expected := theme status notificationBadgeBackground ].
	expected := expected blocResolveColorForTheme: theme.
	aScripter assert
		onSpaceRoot;
		// #'world-conversations-button';
		// #label;
		notExists;
		play.
	aScripter assert
		onSpaceRoot;
		// #'world-conversations-button';
		// #icon;
		value: [ :anIcon | 
				anIcon background isTransparent
					ifTrue: [ Color transparent ]
					ifFalse: [ anIcon background paint color blocResolveColorForTheme: anIcon theme ] ]
			equals: expected;
		play
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> closedToolbarFollowsWorldRegistry [
	<gtExample>
	| scripter dropdown replacement button |
	scripter := self worldWithConversations.
	dropdown := (scripter element query // GtLWorldConversationOverviewDropdown)
			anyOne.
	button := (dropdown query // #'world-conversations-button') anyOne.
	replacement := GtLChatRegistry new.
	scripter
		doStep: [ :step | 
			step
				block: [ scripter model lastChat provider
						privateExecutionState: GtLProviderState scheduled ] ].
	self assertActivityIn: scripter states: #(active).
	scripter
		doStep: [ :step | step block: [ scripter element llmChatRegistry: replacement ] ].
	self assertActivityIn: scripter states: #().
	self assert: dropdown overview chatRegistry == replacement.
	scripter
		doStep: [ :step | 
			step
				block: [ scripter model lastChat provider
						privateExecutionState: GtLProviderState running ] ].
	self assertActivityIn: scripter states: #().
	self assert: (dropdown query // #'world-conversations-button') anyOne == button.
	^ scripter
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> closedToolbarShowsActivity [
	<gtExample>
	| scripter dropdown acpRegistry session button |
	scripter := self closedToolbarShowsOneActiveConversation.
	dropdown := (scripter element query // GtLWorldConversationOverviewDropdown)
			anyOne.
	button := (dropdown query // #'world-conversations-button') anyOne.
	acpRegistry := GtLACPSessionRegistry new.
	session := GtLACPAttentionExamples new context at: 'session'.
	scripter
		doStep: [ :step | 
			step
				block: [ dropdown overview acpRegistry: acpRegistry.
					acpRegistry registerSession: session.
					session prompt: 'Verify toolbar activity' ] ].
	self assertActivityIn: scripter states: #(active).
	self assert: dropdown newActivityTooltip text asString equals: '2 active'.
	scripter
		doStep: [ :step | 
			step
				block: [ GtLACPPermissionScripterExamples new
						receivePermissionIn: session
						requestId: 'world-overview-permission' ] ].
	self assertActivityIn: scripter states: #(active inputNeeded).
	self
		assert: dropdown newActivityTooltip text asString
		equals: '1 active, 1 needs input'.
	scripter
		doStep: [ :step | 
			step
				block: [ acpRegistry removeSession: session.
					scripter model lastChat provider
						privateExecutionState: GtLProviderState idle ] ].
	self assertActivityIn: scripter states: #().
	self assert: dropdown newActivityTooltip text asString equals: 'Conversations'.
	self assert: (dropdown query // #'world-conversations-button') anyOne == button.
	scripter assert
		onSpaceRoot;
		// BrMenuSteppedElement;
		notExists;
		play.
	^ scripter
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> closedToolbarShowsInputOverActivity [
	<gtExample>
	| dropdown scripter acpRegistry activeSession inputSession |
	activeSession := GtLACPAttentionExamples new context at: 'session'.
	activeSession conversationTitle: 'Preparing a change'.
	activeSession prompt: 'Review the proposed changes'.
	inputSession := GtLACPAttentionExamples new nestedContext at: 'session'.
	inputSession conversationTitle: 'Waiting for a decision'.
	acpRegistry := GtLACPSessionRegistry new
			registerSession: activeSession;
			registerSession: inputSession;
			yourself.
	scripter := self scripterWithACPRegistry: acpRegistry.
	self assertActivityIn: scripter states: #(active inputNeeded).
	dropdown := (scripter element query // GtLWorldConversationOverviewDropdown)
			anyOne.
	self
		assert: dropdown newActivityTooltip text asString
		equals: '1 active, 1 needs input'.
	^ scripter
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> closedToolbarShowsOneActiveConversation [
	<gtExample>
	| scripter button |
	scripter := self worldWithConversations.
	button := (scripter element query // #'world-conversations-button') anyOne.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ scripter extent: 800 @ 500.
					scripter model lastChat provider
						privateExecutionState: GtLProviderState running ] ].
	self assertActivityIn: scripter states: #(active).
	self
		assert: (scripter element query // #'world-conversations-button') anyOne == button.
	^ scripter
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> closedToolbarShowsReadyConversation [
	<gtExample>
	| acpRegistry closedSession readySession activeSession scripter dropdown |
	closedSession := GtLACPAttentionExamples new context at: 'session'.
	closedSession conversationTitle: 'Finished conversation'.
	closedSession close.
	self assert: closedSession isClosed.
	acpRegistry := GtLACPSessionRegistry new
			registerSession: closedSession;
			yourself.
	scripter := self scripterWithACPRegistry: acpRegistry.
	self assertActivityIn: scripter states: #().
	readySession := GtLACPAttentionExamples new context at: 'session'.
	readySession conversationTitle: 'Ready to continue'.
	scripter
		doStep: [ :aStep | aStep block: [ acpRegistry registerSession: readySession ] ].
	self assertActivityIn: scripter states: #(ready).
	activeSession := GtLACPAttentionExamples new context at: 'session'.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ acpRegistry registerSession: activeSession.
					activeSession prompt: 'Check another change' ] ].
	self assertActivityIn: scripter states: #(active ready).
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ GtLACPPermissionScripterExamples new
						receivePermissionIn: activeSession
						requestId: 'world-ready-priority-permission' ] ].
	self assertActivityIn: scripter states: #(inputNeeded ready).
	scripter
		doStep: [ :aStep | aStep block: [ acpRegistry removeSession: activeSession ] ].
	self assertActivityIn: scripter states: #(ready).
	dropdown := (scripter element query // GtLWorldConversationOverviewDropdown)
			anyOne.
	self assert: dropdown newActivityTooltip text asString equals: '1 ready'.
	self
		assert: acpRegistry sessions asArray
		equals: {closedSession.
				readySession}.
	^ scripter
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> doubleClickOpensOneConversationTab [
	<gtExample>
	| scripter newestChat |
	scripter := self openedDropdown.
	newestChat := scripter model lastChat.
	scripter doubleClick
		onPopover;
		// #'conversation-overview-list';
		// #scrollable;
		onChildAt: 1;
		play.
	scripter
		checkStep: [ :aStep | aStep value: [ :aWorld | aWorld tabs tabs size ] equals: 2 ].
	scripter
		checkStep: [ :aStep | aStep satisfies: [ :aWorld | aWorld tabs tabs second isSelected ] ].
	scripter assert
		onSpaceRoot;
		// GtPhlowChatToolElement;
		satisfies: [ :aChatTool | aChatTool chat == newestChat ];
		play.
	scripter assert
		onSpaceRoot;
		// (GtPagerSettings isTreePager
				ifTrue: [ #'tree-pager--maximized-toolbar' ]
				ifFalse: [ GtPagerMaximizedPageElementId ]);
		exists;
		play.
	scripter worldStep
		assertTabAtIndex: 2 hasLabel: 'Chat';
		play.
	scripter assert
		onSpaceRoot;
		// BrMenuSteppedElement;
		notExists;
		play.
	^ scripter
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> openedDropdown [
	<gtExample>
	| scripter |
	scripter := self worldWithConversations.
	scripter click
		onSpaceRoot;
		// #'world-conversations-button';
		play.
	scripter assert
		onPopover;
		// #'conversation-overview-list';
		value: [ :aList | aList items collect: #conversation as: Array ]
			equals: {scripter model lastChat.
					scripter model chats first};
		play.
	scripter assert
		onPopover;
		// GtLConversationOverviewElement;
		value: [ :anOverview | 
				| button |
				button := (anOverview query // #'conversation-overview-new-acp-session')
						anyOne.
				(button bounds inSpace left - anOverview bounds inSpace left)
					@ (anOverview bounds inSpace bottom - button bounds inSpace bottom) ]
			equals: 15 @ 10;
		play.
	^ scripter
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> openedDropdownShowsActiveAndPendingACPSessions [
	<gtExample>
	| scripter |
	scripter := self closedToolbarShowsInputOverActivity.
	scripter click
		onSpaceRoot;
		// #'world-conversations-button';
		play.
	scripter assert
		onPopover;
		// #'conversation-overview-list';
		value: [ :aList | 
				(aList items collect: [ :anEntry | anEntry title -> anEntry activity ])
					asDictionary ]
			equals: {'Preparing a change' -> #active.
					'Waiting for a decision' -> #inputNeeded} asDictionary;
		play.
	#('prompting' 'input needed')
		do: [ :aStatus | 
			scripter assert
				onPopover;
				// #'acp-session-state-label';
				@ [ :aLabel | aLabel text asString = aStatus ];
				exists;
				play ].
	^ scripter
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> openedDropdownShowsActiveInternalChatAndReadyACPSession [
	<gtExample>
	| readySession acpRegistry scripter activeChat theme assertInternalStatus |
	readySession := GtLACPAttentionExamples new context at: 'session'.
	readySession conversationTitle: 'Ready to continue'.
	acpRegistry := GtLACPSessionRegistry new
			registerSession: readySession;
			yourself.
	scripter := self scripterWithACPRegistry: acpRegistry.
	self assertActivityIn: scripter states: #(ready).
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ activeChat := scripter element llmChatRegistry
							newChatWithProvider: GtLModelProvider new.
					activeChat lastUpdate: readySession lastChange - 2 hours.
					activeChat provider privateExecutionState: GtLProviderState running ] ].
	self assertActivityIn: scripter states: #(active ready).
	scripter click
		onSpaceRoot;
		// #'world-conversations-button';
		play.
	scripter assert
		onPopover;
		// #'conversation-overview-list';
		value: [ :aList | 
				aList items
					collect: [ :anEntry | anEntry conversation -> anEntry activity ]
					as: Array ]
			equals: {readySession -> #ready.
					activeChat -> #active};
		play.
	theme := scripter element theme.
	assertInternalStatus := [ :aState :aColor | 
		scripter assert
			onPopover;
			// #'internal-chat-state-badge';
			value: [ :aBadge | 
					{aBadge text asString.
						aBadge background paint color blocResolveColorForTheme: aBadge theme} ]
				equals: {aState label.
						aColor blocResolveColorForTheme: theme};
			play ].
	assertInternalStatus
		value: GtLProviderState running
		value: theme status activityBackgroundColor.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ activeChat provider privateExecutionState: GtLProviderState idle ] ].
	assertInternalStatus
		value: GtLProviderState idle
		value: theme status neutralBackgroundColor.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ activeChat provider privateExecutionState: GtLProviderState running ] ].
	assertInternalStatus
		value: GtLProviderState running
		value: theme status activityBackgroundColor.
	scripter assert
		onPopover;
		// #'acp-session-state-marker';
		value: [ :aMarker | 
				{(aMarker query // #'acp-session-state-label') anyOne text asString.
					aMarker background paint color blocResolveColorForTheme: aMarker theme} ]
			equals: {readySession presentationState asString.
					theme status successBackgroundColor blocResolveColorForTheme: theme};
		play.
	scripter assert
		onPopover;
		// #'conversation-overview-list';
		value: [ :aList | 
				((aList query // #'conversation-last-change') all
					collect: [ :aLabel | aLabel text asString ]) asArray ]
			equals: {readySession lastChange asLocal printToMinute.
					activeChat lastUpdate asLocal printToMinute};
		play.
	^ scripter
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> pendingInputOpensItsConversation [
	<gtExample>
	| scripter dropdown context session acpRegistry |
	scripter := self worldWithConversations.
	dropdown := (scripter element query // GtLWorldConversationOverviewDropdown)
			anyOne.
	context := GtLACPAttentionExamples new nestedContext.
	session := context at: 'session'.
	acpRegistry := GtLACPSessionRegistry new.
	acpRegistry registerSession: session.
	scripter
		doStep: [ :aStep | aStep block: [ dropdown overview acpRegistry: acpRegistry ] ].
	self assertActivityIn: scripter states: #(inputNeeded).
	scripter click
		onSpaceRoot;
		// #'world-conversations-button';
		play.
	scripter click
		onPopover;
		// #'acp-session-state-marker';
		play.
	scripter
		checkStep: [ :aStep | aStep value: [ :aWorld | aWorld tabs tabs size ] equals: 2 ].
	scripter
		assertStep: [ :aStep | 
			aStep
				// GtLACPSessionToolElement;
				satisfies: [ :anElement | anElement chat == session ] ].
	scripter assert
		onSpaceRoot;
		// (GtPagerSettings isTreePager
				ifTrue: [ #'tree-pager--maximized-toolbar' ]
				ifFalse: [ GtPagerMaximizedPageElementId ]);
		notExists;
		play.
	GtLACPAttentionScripterExamples new
		assertInteraction: (context at: 'request')
		visibleIn: scripter.
	^ scripter
]

{ #category : #'private - fixtures' }
GtLWorldConversationOverviewDropdownExamples >> scripterWithACPRegistry: aRegistry [
	| world dropdown |
	world := GtWorldElement new llmChatRegistry: GtLChatRegistry new.
	world updateToolbarActions.
	dropdown := (world query // GtLWorldConversationOverviewDropdown) anyOne.
	dropdown overview acpRegistry: aRegistry.
	^ BlScripter new
		extent: 800 @ 500;
		model: aRegistry;
		element: world;
		yourself
]

{ #category : #examples }
GtLWorldConversationOverviewDropdownExamples >> worldWithConversations [
	<gtExample>
	| registry world dropdown scripter newestChange |
	registry := GtLChatRegistry new.
	newestChange := DateAndTime now.
	(registry newChatWithProvider: GtLModelProvider new)
		lastUpdate: newestChange - 1 hour.
	(registry newChatWithProvider: GtLModelProvider new) lastUpdate: newestChange.
	world := GtWorldElement new llmChatRegistry: registry.
	world updateToolbarActions.
	dropdown := (world query // GtLWorldConversationOverviewDropdown) anyOne.
	dropdown overview acpRegistry: GtLACPSessionRegistry new.
	scripter := BlScripter new
			extent: 1400 @ 900;
			model: registry;
			element: world;
			yourself.
	scripter pulseUntilReady.
	self
		assert: (world query // GtLWorldConversationOverviewDropdown) all size
		equals: 1.
	^ scripter
]
