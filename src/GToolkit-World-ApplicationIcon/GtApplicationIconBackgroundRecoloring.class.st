"
I recolor the opaque pixels of a black on white icon: white becomes the background color, black becomes the foreground color, and the anti-aliased grays in between are mixed by their luminance. The alpha of my colors is ignored.
"
Class {
	#name : #GtApplicationIconBackgroundRecoloring,
	#superclass : #GtApplicationIconRecoloring,
	#instVars : [
		'backgroundColor',
		'foregroundColor'
	],
	#category : #'GToolkit-World-ApplicationIcon-Recoloring'
}

{ #category : #accessing }
GtApplicationIconBackgroundRecoloring >> backgroundColor [
	^ backgroundColor
]

{ #category : #accessing }
GtApplicationIconBackgroundRecoloring >> backgroundColor: aColor [
	backgroundColor := aColor
]

{ #category : #accessing }
GtApplicationIconBackgroundRecoloring >> foregroundColor [
	^ foregroundColor
]

{ #category : #accessing }
GtApplicationIconBackgroundRecoloring >> foregroundColor: aColor [
	foregroundColor := aColor
]

{ #category : #initialization }
GtApplicationIconBackgroundRecoloring >> initialize [
	super initialize.
	backgroundColor := Color white.
	foregroundColor := Color black
]

{ #category : #printing }
GtApplicationIconBackgroundRecoloring >> printDescriptionOn: aStream [
	self printColor: backgroundColor on: aStream.
	aStream nextPutAll: ' background, '.
	self printColor: foregroundColor on: aStream.
	aStream nextPutAll: ' foreground'
]

{ #category : #recoloring }
GtApplicationIconBackgroundRecoloring >> recolorOpaque: aColor [
	^ backgroundColor mixed: aColor luminance with: foregroundColor
]
