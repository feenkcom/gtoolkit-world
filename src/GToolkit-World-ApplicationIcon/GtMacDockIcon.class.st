"
I am the icon of a running GlamorousToolkit in the macOS Dock and application switcher. I recolor the icon of the app bundle with a recoloring and apply it to the running application, for example to tell apart several running GT instances:
	(GtMacDockIcon backgroundColor: Color blue) apply.
	(GtMacDockIcon tintColor: Color red) apply.
	GtMacDockIcon reset.
The change lasts until the application quits or is reset.
"
Class {
	#name : #GtMacDockIcon,
	#superclass : #Object,
	#instVars : [
		'recoloring',
		'baseForm',
		'application'
	],
	#category : #'GToolkit-World-ApplicationIcon-MacOS'
}

{ #category : #'instance creation' }
GtMacDockIcon class >> backgroundColor: aColor [
	^ self new
		recoloring: (GtApplicationIconBackgroundRecoloring new backgroundColor: aColor)
]

{ #category : #'instance creation' }
GtMacDockIcon class >> backgroundColor: aBackgroundColor foregroundColor: aForegroundColor [
	^ self new
		recoloring: (GtApplicationIconBackgroundRecoloring new
				backgroundColor: aBackgroundColor;
				foregroundColor: aForegroundColor)
]

{ #category : #actions }
GtMacDockIcon class >> reset [
	^ self new reset
]

{ #category : #'instance creation' }
GtMacDockIcon class >> tintColor: aColor [
	^ self new recoloring: (GtApplicationIconTintRecoloring new tintColor: aColor)
]

{ #category : #actions }
GtMacDockIcon >> apply [
	| anImage |
	anImage := GtMacNSImage fromForm: self recoloredForm.
	[ application iconImage: anImage ] ensure: [ anImage dispose ]
]

{ #category : #accessing }
GtMacDockIcon >> baseForm [
	^ baseForm ifNil: [ baseForm := application bundleIconForm ]
]

{ #category : #accessing }
GtMacDockIcon >> baseForm: aForm [
	baseForm := aForm
]

{ #category : #actions }
GtMacDockIcon >> gtApplyActionFor: anAction [
	<gtAction>
	OSPlatform current isMacOS ifFalse: [ ^ anAction noAction ].
	^ anAction button
		label: 'Apply';
		icon: BrGlamorousVectorIcons accept;
		tooltip: 'Show the recolored icon in the Dock';
		priority: 1;
		action: [ self apply ]
]

{ #category : #views }
GtMacDockIcon >> gtPreviewFor: aView [
	<gtView>
	^ aView explicit
		title: 'Preview';
		priority: 1;
		question: 'How does the recolored icon look next to the original one?';
		stencil: [ BrHorizontalPane new
				fitContent;
				padding: (BlInsets all: 10);
				cellSpacing: 20;
				addChildren: ({'Bundle' -> self baseForm.
						'Recolored' -> self recoloredForm}
						collect: [ :each | self previewElementNamed: each key of: each value ]) ]
]

{ #category : #actions }
GtMacDockIcon >> gtResetActionFor: anAction [
	<gtAction>
	OSPlatform current isMacOS ifFalse: [ ^ anAction noAction ].
	^ anAction button
		label: 'Reset';
		icon: BrGlamorousVectorIcons cancel;
		tooltip: 'Show the icon of the app bundle in the Dock again';
		priority: 2;
		action: [ self reset ]
]

{ #category : #initialization }
GtMacDockIcon >> initialize [
	super initialize.
	application := GtMacApplication new.
	recoloring := GtApplicationIconBackgroundRecoloring new
]

{ #category : #private }
GtMacDockIcon >> previewElementNamed: aName of: aForm [
	^ BrVerticalPane new
		fitContent;
		cellSpacing: 5;
		addChildren: {BrLabel new
					aptitude: BrGlamorousLabelAptitude;
					text: aName.
				BrFrame new
					fitContent;
					background: Color gray;
					addChild: (aForm scaledToSize: 256 @ 256) asElement}
]

{ #category : #printing }
GtMacDockIcon >> printOn: aStream [
	super printOn: aStream.
	aStream nextPutAll: ' ('.
	recoloring printDescriptionOn: aStream.
	aStream nextPut: $)
]

{ #category : #accessing }
GtMacDockIcon >> recoloredForm [
	^ recoloring recolor: self baseForm
]

{ #category : #accessing }
GtMacDockIcon >> recoloring [
	^ recoloring
]

{ #category : #accessing }
GtMacDockIcon >> recoloring: aRecoloring [
	recoloring := aRecoloring
]

{ #category : #actions }
GtMacDockIcon >> reset [
	application resetIcon
]
