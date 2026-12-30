Class {
	#name : #LeDatabaseOverviewListItemElement,
	#superclass : #BrHorizontalPane,
	#instVars : [
		'label',
		'actOnButton',
		'item'
	],
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
LeDatabaseOverviewListItemElement >> initialize [
	| aToolbar |
	super initialize.
	
	self
		hMatchParent;
		vFitContent;
		alignCenterLeft;
		padding: (BlInsets all: 1).
	
	label := self newCandidateLabel.
	actOnButton := self newActOnButton.

	aToolbar := BrHorizontalPane new
		fitContent;
		background: Color transparent;
		addChildren: { actOnButton }.

	self addChildren: { 
		label.
		aToolbar
	}.
	
	self addAptitude: (BrStyleCommonAptitude new
		@ aToolbar;
		default: [ :aStyle | aStyle visibility: BlVisibility gone ];
		when: [ :aState | aState hovered or: aState selected ]
			style: [ :aStyle | aStyle visibility: BlVisibility visible ] ).
]

{ #category : #accessing }
LeDatabaseOverviewListItemElement >> item [
	^ item
]

{ #category : #accessing }
LeDatabaseOverviewListItemElement >> item: anObject [
	item := anObject.
	
	self onItemChanged
]

{ #category : #accessing }
LeDatabaseOverviewListItemElement >> newActOnButton [
	^ BrButton new
		id: GtSpotterCandidateActOnButtonId;
		aptitude: BrGlamorousButtonWithIconAptitude;
		icon: BrGlamorousVectorIcons accept;
		label: 'Show page';
		action: [ :aButton | 
			BlSpace spawnPage: self item page from: aButton ];
		beTinySize;
		yourself
]

{ #category : #accessing }
LeDatabaseOverviewListItemElement >> newCandidateLabel [
	^ BrLabel new
		hMatchParent;
		"beSmallSize;"
		aptitude: BrGlamorousLabelAptitude new;
		addAptitude: LeDatabaseOverviewListItemAptitude new
]

{ #category : #accessing }
LeDatabaseOverviewListItemElement >> onItemChanged [
	label text: self item page title.

	self item isForPage
		ifTrue: [ actOnButton visibility: BlVisibility visible ]
		ifFalse: [ actOnButton visibility: BlVisibility gone ]
]
