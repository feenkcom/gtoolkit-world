"
I am the abstract recoloring of the GlamorousToolkit icon: a white plate with black glyphs over a black, translucent shadow. I keep transparent pixels and let my subclasses recolor the opaque ones. I take a translucent pixel as the edge of the plate over the shadow: it gets the recolored white mixed with black by its luminance, so the shadow stays black.
"
Class {
	#name : #GtApplicationIconRecoloring,
	#superclass : #Object,
	#category : #'GToolkit-World-ApplicationIcon-Recoloring'
}

{ #category : #testing }
GtApplicationIconRecoloring class >> isAbstract [
	^ self = GtApplicationIconRecoloring
]

{ #category : #printing }
GtApplicationIconRecoloring >> printColor: aColor on: aStream [
	aColor name = #unnamed
		ifTrue: [ aStream
				nextPut: $#;
				nextPutAll: aColor asHexString ]
		ifFalse: [ aStream nextPutAll: aColor name ]
]

{ #category : #printing }
GtApplicationIconRecoloring >> printDescriptionOn: aStream [
	self subclassResponsibility
]

{ #category : #printing }
GtApplicationIconRecoloring >> printOn: aStream [
	super printOn: aStream.
	aStream nextPutAll: ' ('.
	self printDescriptionOn: aStream.
	aStream nextPut: $)
]

{ #category : #recoloring }
GtApplicationIconRecoloring >> recolor: aForm [
	| aPlateColor |
	aPlateColor := self recolorOpaque: Color white.
	^ aForm collectColors: [ :aColor | self recolor: aColor onPlate: aPlateColor ]
]

{ #category : #recoloring }
GtApplicationIconRecoloring >> recolor: aColor onPlate: aPlateColor [
	aColor isTransparent ifTrue: [ ^ aColor ].
	aColor isOpaque ifTrue: [ ^ self recolorOpaque: aColor ].
	^ (aPlateColor mixed: aColor luminance with: Color black) alpha: aColor alpha
]

{ #category : #recoloring }
GtApplicationIconRecoloring >> recolorOpaque: aColor [
	^ self subclassResponsibility
]
