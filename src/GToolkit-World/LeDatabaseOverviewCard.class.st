Class {
	#name : #LeDatabaseOverviewCard,
	#superclass : #LeDatabaseOverviewVerticalCard,
	#category : #'GToolkit-World-Sections'
}

{ #category : #testing }
LeDatabaseOverviewCard >> canRemoveDatabase [
	| parent |
	parent := self database parent.
	parent ifNil: [ ^ false ].
	self database readOnly = true ifTrue: [ ^ false ].
	self database == parent primaryDB ifTrue: [ ^ false ].
	self database == parent playgroundDB ifTrue: [ ^ false ].
	^ parent registeredDBs includes: self database
]

{ #category : #building }
LeDatabaseOverviewCard >> createContainer [
	^ super createContainer
		id: #'knowledge-base-card';
		yourself
]

{ #category : #building }
LeDatabaseOverviewCard >> createRemoveButton [
	| button |
	button := (LeDatabaseOverviewRemoveDropdownContentStencil newButtonFor: self)
			beTinySize.
	button aptitude - BrGlamorousButtonRectangularAptitude
		+ (BrGlamorousButtonRectangularAptitude paddingScale: 0).
	^ button
]

{ #category : #building }
LeDatabaseOverviewCard >> createTitleEditor [
	| editor |
	editor := BrEditableLabel new.
	^ editor
		hFitContentLimited;
		vFitContent;
		aptitude: (BrGlamorousEditableLabelAptitude new
				defaultBackground: Color transparent;
				defaultFont: editor theme header titleFont);
		text: self title;
		when: BrEditorAcceptWish
			do: [ :wish | 
				self database databaseName: (wish text asString trimBoth ifEmpty: [ nil ]).
				editor text: self databaseName.
				editor loseFocus ];
		when: BrEditorCancelWish
			do: [ :wish | 
				editor text: self databaseName.
				editor loseFocus ];
		yourself
]

{ #category : #building }
LeDatabaseOverviewCard >> createTitleElement [
	| titleRow |
	self database readOnly = true
		ifTrue: [ ^ super createTitleElement beReadOnlyWithoutSelection ].
	titleRow := BrHorizontalPane new
			hMatchParent;
			vFitContent;
			alignCenterLeft;
			margin: (BlInsets
					top: 5
					left: 5
					bottom: 0
					right: 10);
			addChild: self createTitleEditor;
			yourself.
	self canRemoveDatabase ifTrue: [ titleRow addChild: self createRemoveButton ].
	^ titleRow
]

{ #category : #building }
LeDatabaseOverviewCard >> createToolbarElement [
	| toolbar |
	toolbar := self database readOnly = true
			ifTrue: [ LeDatabaseOverviewReadMoreToolbarStencilBuilder new
					card: self;
					asElement ]
			ifFalse: [ super createToolbarElement ].
	toolbar
		addChild: (BrButton new
				id: #'inspect-knowledge-base';
				aptitude: BrGlamorousButtonWithIconAptitude;
				icon: BrGlamorousVectorIcons inspect;
				label: 'Inspect knowledge base';
				action: [ :aButton | self spawnObject: self database from: aButton ]).
	^ toolbar
]

{ #category : #accessing }
LeDatabaseOverviewCard >> databaseName [
	^ self database databaseName ifNil: [ 'Unnamed knowledge base' ]
]

{ #category : #defaults }
LeDatabaseOverviewCard >> defaultDescription [
	^ self database localStoreRootDirectory
		ifNil: [ self databaseName ]
		ifNotNil: [ :directory | directory fullName ]
]

{ #category : #defaults }
LeDatabaseOverviewCard >> defaultTitle [
	^ self databaseName
]

{ #category : #initialization }
LeDatabaseOverviewCard >> initialize [
	super initialize.
	self withPageAndSnippetCounts.
	self editableToolbar
]

{ #category : #actions }
LeDatabaseOverviewCard >> removeDatabase [
	self canRemoveDatabase
		ifTrue: [ self database removeFromParentDatabaseUpdatingProperties ]
]
