Class {
	#name : #LeDatabaseOverviewReadMoreToolbarStencilBuilder,
	#superclass : #BrStencilBuilder,
	#instVars : [
		'card'
	],
	#category : #'GToolkit-World-Helpers'
}

{ #category : #'api - instantiation' }
LeDatabaseOverviewReadMoreToolbarStencilBuilder >> buildDefault [
	| aCard |
	aCard := self card.
	^ BrToolbar new
		aptitude: (BrGlamorousToolbarAptitude new spacing: 5);
		fitContent;
		addChild: (BrButton new
				aptitude: BrGlamorousButtonWithIconAndLabelAptitude;
				icon: LeIcons lepiterIcon;
				label: 'Read more';
				action: [ :aButton :aModel :anEvent | aCard page ifNotNil: [ aCard spawnPage: aCard page from: aButton ] ])
]

{ #category : #accessing }
LeDatabaseOverviewReadMoreToolbarStencilBuilder >> card [
	^ card
]

{ #category : #accessing }
LeDatabaseOverviewReadMoreToolbarStencilBuilder >> card: anObject [
	card := anObject
]

{ #category : #'api - instantiation' }
LeDatabaseOverviewReadMoreToolbarStencilBuilder >> paramsOn: aStencilExecutor [
	super paramsOn: aStencilExecutor.
	aStencilExecutor push: card
]

{ #category : #initialization }
LeDatabaseOverviewReadMoreToolbarStencilBuilder >> reset [
	card := nil.
	super reset
]
