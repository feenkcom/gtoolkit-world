"
I mix every opaque pixel of an icon with a tint color, by my strength. The alpha of the tint color is ignored.
"
Class {
	#name : #GtApplicationIconTintRecoloring,
	#superclass : #GtApplicationIconRecoloring,
	#instVars : [
		'tintColor',
		'strength'
	],
	#category : #'GToolkit-World-ApplicationIcon-Recoloring'
}

{ #category : #initialization }
GtApplicationIconTintRecoloring >> initialize [
	super initialize.
	tintColor := Color white.
	strength := 0.65
]

{ #category : #printing }
GtApplicationIconTintRecoloring >> printDescriptionOn: aStream [
	self printColor: tintColor on: aStream.
	aStream
		nextPutAll: ' tint at ';
		print: (strength * 100) rounded;
		nextPut: $%
]

{ #category : #recoloring }
GtApplicationIconTintRecoloring >> recolorOpaque: aColor [
	^ tintColor mixed: strength with: aColor
]

{ #category : #accessing }
GtApplicationIconTintRecoloring >> strength [
	^ strength
]

{ #category : #accessing }
GtApplicationIconTintRecoloring >> strength: aNumber [
	strength := aNumber
]

{ #category : #accessing }
GtApplicationIconTintRecoloring >> tintColor [
	^ tintColor
]

{ #category : #accessing }
GtApplicationIconTintRecoloring >> tintColor: aColor [
	tintColor := aColor
]
