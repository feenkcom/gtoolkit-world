Class {
	#name : #LeDatabaseOverviewVerticalCard,
	#superclass : #LeDatabaseOverviewBaseCard,
	#instVars : [
		'details',
		'toolbarStencil'
	],
	#category : #'GToolkit-World-Sections'
}

{ #category : #'view creation' }
LeDatabaseOverviewVerticalCard >> create [
	| container detailsPane contents |
	detailsPane := BrVerticalPane new
			hMatchParent;
			vFitContent.
	detailsPane
		addChild: self createTitleElement;
		addChild: self createDatabaseDescriptionElement.

	contents := BrVerticalPane new matchParent.
	contents addChild: detailsPane.
	contents
		addChild: self createTabGroup;
		addChild: self createToolbarElement.
	container := self createContainer.
	container addChild: contents.
	container
		addAptitude: (BrGlamorousWithHorizontalResizerAptitude new
				beRight;
				resizerDo: [ :aResizer | 
					container
						addAptitude: (BrLazyStyleCommonAptitude new
								default: [ :aStyle | aStyle do: [ :aWidget | aResizer visibility: BlVisibility hidden ] ];
								hovered: [ :aStyle | 
									aStyle
										do: [ :aWidget | aResizer visibility: BlVisibility visible ]
										after: [ :aWidget | aResizer visibility: BlVisibility hidden ] ]) ]).
	container
		addAptitude: (BrGlamorousWithVerticalResizerAptitude new
				beBottom;
				resizerDo: [ :aResizer | 
					container
						addAptitude: (BrLazyStyleCommonAptitude new
								default: [ :aStyle | aStyle do: [ :aWidget | aResizer visibility: BlVisibility hidden ] ];
								hovered: [ :aStyle | 
									aStyle
										do: [ :aWidget | aResizer visibility: BlVisibility visible ]
										after: [ :aWidget | aResizer visibility: BlVisibility hidden ] ]) ]).
	^ container
]

{ #category : #'private - widgets' }
LeDatabaseOverviewVerticalCard >> createContainer [
	^ BrButton new
		layout: BlLinearLayout horizontal;
		exact: 300 @ 400;
		background: BlTheme default default contentBackground;
		geometry: self class cardGeometry;
		aptitude: BrShadowAptitude new + BrGlamorousButtonWithLabelTooltipAptitude2 new;
		label: self description;
		padding: (BlInsets
				top: 10
				left: 10
				bottom: 10
				right: 0);
		margin: (BlInsets
				top: self spaceGap
				left: 2 * self spaceGap
				bottom: 2 * self spaceGap
				right: 2 * self spaceGap);
		action: self action;
		addAptitude: (GtPhlowBrowseDefinitionAptitude new definition: [ self definingMethod ])
]

{ #category : #'private - widgets' }
LeDatabaseOverviewVerticalCard >> createDatabaseDescriptionElement [
	^ LeDatabaseOverviewDescriptionElement new
		databaseViewModel: self database asContentUIModel;
		details: self details;
		hMatchParent;
		vFitContent
]

{ #category : #'private - widgets' }
LeDatabaseOverviewVerticalCard >> createTabGroup [
	^ LeDatabaseOverviewTabGroupElement new
		margin: (BlInsets all: 10);
		databaseViewModel: self database asContentUIModel
]

{ #category : #'private - widgets' }
LeDatabaseOverviewVerticalCard >> createTitleElement [
	| editor |
	editor := BrEditor new.
	^ editor
		hMatchParent
		vFitContent;
		padding: (BlInsets top: 10 left: 10 bottom: 0 right: 10);
		aptitude: (BrGlamorousRegularEditorAptitude new defaultFont: editor theme header titleFont);
		text: self title
]

{ #category : #'private - widgets' }
LeDatabaseOverviewVerticalCard >> createToolbarElement [
	^ self toolbarStencil
		card: self;
		asElement
]

{ #category : #'api - database' }
LeDatabaseOverviewVerticalCard >> databaseSnippets [
	^ self database pages flatCollect: #allChildrenDepthFirst
]

{ #category : #initialization }
LeDatabaseOverviewVerticalCard >> defaultAction [
	^ [  ]
]

{ #category : #initialization }
LeDatabaseOverviewVerticalCard >> defaultDescription [
	^ self page ifNil: [ super defaultDescription ] ifNotNil: [ :aPage | aPage title ]
]

{ #category : #initialization }
LeDatabaseOverviewVerticalCard >> defaultTitle [
	^ self pageName ifNil: [ 'A Home Page Card' ] ifNotNil: [ :aString | aString ]
]

{ #category : #'api - details' }
LeDatabaseOverviewVerticalCard >> details [
	^ details
]

{ #category : #'api - details' }
LeDatabaseOverviewVerticalCard >> details: anObject [
	details := anObject
]

{ #category : #'api - toolbar' }
LeDatabaseOverviewVerticalCard >> editableToolbar [
	"For knowledge bases that are supposed to be edited by users, e.g., personal notes."

	self toolbarStencil: LeDatabaseOverviewEditToolbarStencilBuilder new
]

{ #category : #initialization }
LeDatabaseOverviewVerticalCard >> initialize [
	super initialize.
	self readMoreToolbar
]

{ #category : #'api - toolbar' }
LeDatabaseOverviewVerticalCard >> readMoreToolbar [
	"For knowledge bases that served as read-only books.
	In other words, for knowledge bases that are NOT used to personal notes."

	self toolbarStencil: LeDatabaseOverviewReadMoreToolbarStencilBuilder new
]

{ #category : #'api - toolbar' }
LeDatabaseOverviewVerticalCard >> toolbarStencil [
	^ toolbarStencil
]

{ #category : #'api - toolbar' }
LeDatabaseOverviewVerticalCard >> toolbarStencil: aStencilBuilder [
	toolbarStencil := aStencilBuilder asStencilBuilder: LeDatabaseOverviewReadMoreToolbarStencilBuilder
]

{ #category : #configuration }
LeDatabaseOverviewVerticalCard >> withPageAndSnippetCounts [
	self
		details: [ :db | 
			| pages snippets |
			pages := db pages select: #shouldAppearInIndexOrDailyNotes.
			snippets := pages
					sum: [ :page | page allChildrenDepthFirst size ]
					ifEmpty: [ 0 ].
			pages size asString , ' pages | ' , snippets asString , ' snippets' ]
]
