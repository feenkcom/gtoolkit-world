"
Examples of tools from the GtWorld menu used especially in “A quick tour of GT”.
See {{gtClass:name=GtHomeToolsSection}} for the source buttons.
"
Class {
	#name : #GtWorldMenuExamples,
	#superclass : #Object,
	#category : #'GToolkit-World-Examples'
}

{ #category : #'as yet unclassified' }
GtWorldMenuExamples >> codeChangesElement [
	<gtExample>
	^ GtEpiceaStencil new create
]

{ #category : #'as yet unclassified' }
GtWorldMenuExamples >> coderElement [
	<gtExample>
	^ GtCoderStencil new create
]

{ #category : #examples }
GtWorldMenuExamples >> emptyKnowledgeBasesElement [
	<gtExample>
	<return: #LeDatabaseOverviewElement>
	| element |
	element := (LeLepiterToolStencil new knowledgeBase: LeLogicalDatabase new)
			create.
	self assert: (element query // #'knowledge-base-card') anyOne isNil.
	self assert: (element query // #'add-knowledge-base') anyOne isEnabled.
	^ element
]

{ #category : #'as yet unclassified' }
GtWorldMenuExamples >> gitToolElement [
	<gtExample>
	^ GtGitStencil new create
]

{ #category : #examples }
GtWorldMenuExamples >> inspectKnowledgeBaseCard [
	<gtExample>
	<return: #BlScripter>
	| scripter tools |
	scripter := self knowledgeBaseCards.
	tools := OrderedCollection new.
	scripter element
		when: GtPhlowObjectToSpawn
		do: [ :event | 
			tools add: event tool.
			event consumed: true ].
	scripter click
		// #'knowledge-base-card';
		@ 2;
		// #'inspect-knowledge-base';
		play.
	self assert: tools size equals: 1.
	self assert: (tools first isKindOf: GtInspectorTool).
	self assert: tools first object == scripter model registeredDBs first.
	^ scripter
]

{ #category : #examples }
GtWorldMenuExamples >> knowledgeBaseCards [
	<gtExample>
	<return: #BlScripter>
	| fixture logical scripter cards title removeButton |
	fixture := LeInMemoryDatabaseExamples new.
	logical := LeLogicalDatabase primaryDB: (fixture emptyDatabaseNamed: 'Notes').
	[ logical addDB: (fixture emptyDatabaseNamed: 'Notes').
	scripter := BlScripter new
			extent: 1080 @ 500;
			model: logical;
			element: (LeLepiterToolStencil new knowledgeBase: logical) create;
			pulseUntilReady.
	cards := (scripter element query // #'knowledge-base-card') all.
	self assert: cards size equals: 2.
	self
		assert: (cards first query // LeDatabaseOverviewTabGroupElement) anyOne database
				== logical primaryDB.
	self
		assert: (cards second query // LeDatabaseOverviewTabGroupElement) anyOne
				database == logical registeredDBs first.
	self assert: (cards first query // #'remove-knowledge-base') anyOne isNil.
	title := (cards second query // BrEditableLabel) anyOne.
	removeButton := (cards second query // #'remove-knowledge-base') anyOne.
	self assert: removeButton isNotNil.
	self assert: removeButton bounds inSpace left >= title bounds inSpace right.
	self
		assert: (removeButton bounds inSpace center y
				between: title bounds inSpace top
				and: title bounds inSpace bottom).
	self
		assert: cards first bounds inSpace right <= cards second bounds inSpace left.
	self
		assert: (scripter element query // LeDatabaseOverviewAddCard) anyOne isNotNil ]
		ensure: [ logical databasesDo: #stopMonitoring ].
	^ scripter
]

{ #category : #'as yet unclassified' }
GtWorldMenuExamples >> knowledgeBasesElement [
	<gtExample>
	<return: #LeDatabaseOverviewElement>
	^ (LeLepiterToolStencil new
		knowledgeBase: LeDatabasesRegistry uniqueInstance currentLoadedDefaultLogicalDatabase)
		create
]

{ #category : #'as yet unclassified' }
GtWorldMenuExamples >> monitorElement [
	<gtExample>
	^ (GtInspector createOn: GtMonitor new) maximized
]

{ #category : #'as yet unclassified' }
GtWorldMenuExamples >> openWorldMenuOutsideScripter [
	<gtExample>
	<return: #GtWorldElement>
	^ GtWorldByScripterExamples new openWorldMenu elementWithoutParent
]

{ #category : #'as yet unclassified' }
GtWorldMenuExamples >> primaryDBElement [
	<gtExample>
	<return: #GtInspector>
	^ GtInspector newOn: LeDatabase primaryDB
]

{ #category : #examples }
GtWorldMenuExamples >> protectedKnowledgeBaseCards [
	<gtExample>
	<return: #LeDatabaseOverviewElement>
	| fixture logical element |
	fixture := LeInMemoryDatabaseExamples new.
	logical := LeLogicalDatabase primaryDB: (fixture emptyDatabaseNamed: 'Notes').
	[ logical playgroundDB: (fixture emptyDatabaseNamed: 'Playground').
	logical addDB: (fixture emptyDatabaseNamed: 'Book').
	logical registeredDBs first readOnly: true.
	element := (LeLepiterToolStencil new knowledgeBase: logical) create.
	self assert: (element query // #'knowledge-base-card') all size equals: 3.
	self assert: (element query // #'inspect-knowledge-base') all size equals: 3.
	self assert: (element query // #'remove-knowledge-base') anyOne isNil ]
		ensure: [ logical databasesDo: #stopMonitoring ].
	^ element
]

{ #category : #examples }
GtWorldMenuExamples >> removeKnowledgeBaseCard [
	<gtExample>
	<return: #BlScripter>
	| scripter folder |
	scripter := self knowledgeBaseCards.
	folder := scripter model registeredDBs first localStoreRootDirectory.
	scripter click
		// #'remove-knowledge-base';
		play.
	scripter assert
		onSpaceRoot;
		// #'confirm-remove-knowledge-base';
		exists;
		play.
	self assert: scripter model registeredDBs size equals: 1.
	scripter click
		onSpaceRoot;
		// #'confirm-remove-knowledge-base';
		play.
	scripter pulseUntilReady.
	self assert: scripter model registeredDBs isEmpty.
	self assert: folder exists.
	self
		assert: (scripter element query // #'knowledge-base-card') all size
		equals: 1.
	self
		assert: (scripter element query // LeDatabaseOverviewTabGroupElement) anyOne
				database == scripter model primaryDB.
	^ scripter
]

{ #category : #'as yet unclassified' }
GtWorldMenuExamples >> transcriptElement [
	<gtExample>
	^ GtTranscriptStencil new
]

{ #category : #'as yet unclassified' }
GtWorldMenuExamples >> worldElementOutsideScripter [
	<gtExample>
	<return: #GtWorldElement>
	^ GtWorldByScripterExamples new worldElementInScripter elementWithoutParent
]
