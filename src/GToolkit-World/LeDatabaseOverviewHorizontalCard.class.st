Class {
	#name : #LeDatabaseOverviewHorizontalCard,
	#superclass : #LeDatabaseOverviewBaseCard,
	#instVars : [
		'details',
		'toolbarStencil'
	],
	#category : #'GToolkit-World-Sections'
}

{ #category : #'view creation' }
LeDatabaseOverviewHorizontalCard >> create [
	| container detailsPane contents |
	detailsPane := BrVerticalPane new matchParent.
	detailsPane
		addChild: self createTitleElement;
		addChild: self createDatabaseDescriptionElement;
		addChild: self createToolbarElement.

	contents := BrHorizontalPane new matchParent.
	contents addChild: detailsPane.
	contents addChild: self createTabGroup.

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
LeDatabaseOverviewHorizontalCard >> createContainer [
	^ BrButton new
		layout: BlLinearLayout horizontal;
		exact: 500 @ 250;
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
LeDatabaseOverviewHorizontalCard >> createDatabaseDescriptionElement [
	^ LeDatabaseOverviewDescriptionElement new
		databaseViewModel: self database asContentUIModel;
		details: self details
]

{ #category : #'private - widgets' }
LeDatabaseOverviewHorizontalCard >> createTabGroup [
	^ LeDatabaseOverviewTabGroupElement new
		margin: (BlInsets all: 10);
		databaseViewModel: self database asContentUIModel
]

{ #category : #'private - widgets' }
LeDatabaseOverviewHorizontalCard >> createTitleElement [
	^ BrEditor new
		hMatchParent
		vFitContent;
		padding: (BlInsets all: 10);
		aptitude: (BrGlamorousRegularEditorAptitude new bold; fontSize: 18);
		text: self title
]

{ #category : #'private - widgets' }
LeDatabaseOverviewHorizontalCard >> createToolbarElement [
	^ self toolbarStencil
		card: self;
		asElement
]

{ #category : #'api - database' }
LeDatabaseOverviewHorizontalCard >> databaseSnippets [
	^ self database pages flatCollect: #allChildrenDepthFirst
]

{ #category : #initialization }
LeDatabaseOverviewHorizontalCard >> defaultAction [
	^ [  ]
]

{ #category : #initialization }
LeDatabaseOverviewHorizontalCard >> defaultDescription [
	^ self page ifNil: [ super defaultDescription ] ifNotNil: [ :aPage | aPage title ]
]

{ #category : #initialization }
LeDatabaseOverviewHorizontalCard >> defaultTitle [
	^ self pageName ifNil: [ 'A Home Page Card' ] ifNotNil: [ :aString | aString ]
]

{ #category : #'api - details' }
LeDatabaseOverviewHorizontalCard >> details [
	^ details
]

{ #category : #'api - details' }
LeDatabaseOverviewHorizontalCard >> details: anObject [
	details := anObject
]

{ #category : #'api - toolbar' }
LeDatabaseOverviewHorizontalCard >> editableToolbar [
	"For knowledge bases that are supposed to be edited by users, e.g., personal notes."

	self toolbarStencil: LeDatabaseOverviewEditToolbarStencilBuilder new
]

{ #category : #initialization }
LeDatabaseOverviewHorizontalCard >> initialize [
	super initialize.
	self readMoreToolbar
]

{ #category : #'api - toolbar' }
LeDatabaseOverviewHorizontalCard >> readMoreToolbar [
	"For knowledge bases that served as read-only books.
	In other words, for knowledge bases that are NOT used to personal notes."

	self toolbarStencil: LeDatabaseOverviewReadMoreToolbarStencilBuilder new
]

{ #category : #'api - toolbar' }
LeDatabaseOverviewHorizontalCard >> toolbarStencil [
	^ toolbarStencil
]

{ #category : #'api - toolbar' }
LeDatabaseOverviewHorizontalCard >> toolbarStencil: aStencilBuilder [
	toolbarStencil := aStencilBuilder asStencilBuilder: LeDatabaseOverviewReadMoreToolbarStencilBuilder
]
