"
I show how the recolorings change the pixels of an application icon: the opaque plate and glyphs, the translucent plate edge and the shadow, on a small sample icon.
"
Class {
	#name : #GtApplicationIconRecoloringExamples,
	#superclass : #Object,
	#category : #'GToolkit-World-ApplicationIcon-Examples'
}

{ #category : #asserting }
GtApplicationIconRecoloringExamples >> assertColor: anActualColor equals: anExpectedColor [
	self
		assert: ({anActualColor red - anExpectedColor red.
				anActualColor green - anExpectedColor green.
				anActualColor blue - anExpectedColor blue.
				anActualColor alpha - anExpectedColor alpha}
				allSatisfy: [ :aDifference | aDifference abs < 0.01 ])
		description: [ anActualColor printString , ' is not '
				, anExpectedColor printString ]
]

{ #category : #asserting }
GtApplicationIconRecoloringExamples >> assertColorAt: aPoint of: aForm equals: anExpectedColor [
	self assertColor: (aForm colorAt: aPoint) equals: anExpectedColor
]

{ #category : #'examples - recoloring' }
GtApplicationIconRecoloringExamples >> blueBackgroundRecoloredSample [
	<gtExample>
	<return: #Form>
	| aForm |
	aForm := (GtApplicationIconBackgroundRecoloring new backgroundColor: Color blue)
			recolor: self sampleIconForm.
	self
		assertColorAt: 0 @ 0
		of: aForm
		equals: Color blue.
	self
		assertColorAt: 1 @ 0
		of: aForm
		equals: Color black.
	self
		assertColorAt: 2 @ 0
		of: aForm
		equals: (Color blue mixed: 0.5 with: Color black).
	self assert: (aForm colorAt: 3 @ 0) isTransparent.
	self
		assertColorAt: 4 @ 0
		of: aForm
		equals: (Color blue alpha: 0.5).
	self
		assertColorAt: 5 @ 0
		of: aForm
		equals: (Color black alpha: 0.2).
	self
		assertColorAt: 6 @ 0
		of: aForm
		equals: ((Color blue mixed: 0.5 with: Color black) alpha: 0.7).
	^ aForm
]

{ #category : #'examples - recoloring' }
GtApplicationIconRecoloringExamples >> blueTintRecoloredSample [
	<gtExample>
	<return: #Form>
	| aForm |
	aForm := (GtApplicationIconTintRecoloring new tintColor: Color blue)
			recolor: self sampleIconForm.
	self
		assertColorAt: 0 @ 0
		of: aForm
		equals: (Color
				r: 0.35
				g: 0.35
				b: 1).
	self
		assertColorAt: 1 @ 0
		of: aForm
		equals: (Color
				r: 0
				g: 0
				b: 0.65).
	self
		assertColorAt: 2 @ 0
		of: aForm
		equals: (Color
				r: 0.175
				g: 0.175
				b: 0.825).
	self assert: (aForm colorAt: 3 @ 0) isTransparent.
	self
		assertColorAt: 4 @ 0
		of: aForm
		equals: ((Color
				r: 0.35
				g: 0.35
				b: 1) alpha: 0.5).
	self
		assertColorAt: 5 @ 0
		of: aForm
		equals: (Color black alpha: 0.2).
	self
		assertColorAt: 6 @ 0
		of: aForm
		equals: ((Color
				r: 0.175
				g: 0.175
				b: 0.5) alpha: 0.7).
	^ aForm
]

{ #category : #'examples - recoloring' }
GtApplicationIconRecoloringExamples >> sampleIconForm [
	<gtExample>
	<return: #Form>
	| aForm |
	aForm := Form extent: 7 @ 1 depth: 32.
	{Color white.
		Color black.
		Color gray.
		Color transparent.
		Color white alpha: 0.5.
		Color black alpha: 0.2.
		Color gray alpha: 0.7}
		withIndexDo: [ :aColor :anIndex | aForm colorAt: (anIndex - 1) @ 0 put: aColor ].
	^ aForm
]

{ #category : #'examples - recoloring' }
GtApplicationIconRecoloringExamples >> whiteOnDarkBlueRecoloredSample [
	<gtExample>
	<return: #Form>
	| aDarkBlue aRecoloring aForm |
	aDarkBlue := Color
			r: 0.1
			g: 0.1
			b: 0.3.
	aRecoloring := GtApplicationIconBackgroundRecoloring new
			backgroundColor: aDarkBlue;
			foregroundColor: Color white.
	self
		assert: aRecoloring printString
		equals: 'a GtApplicationIconBackgroundRecoloring (#19194C background, white foreground)'.
	aForm := aRecoloring recolor: self sampleIconForm.
	self
		assertColorAt: 0 @ 0
		of: aForm
		equals: aDarkBlue.
	self
		assertColorAt: 1 @ 0
		of: aForm
		equals: Color white.
	self
		assertColorAt: 4 @ 0
		of: aForm
		equals: (aDarkBlue alpha: 0.5).
	self
		assertColorAt: 5 @ 0
		of: aForm
		equals: (Color black alpha: 0.2).
	self
		assertColorAt: 6 @ 0
		of: aForm
		equals: ((Color
				r: 0.05
				g: 0.05
				b: 0.15) alpha: 0.7).
	^ aForm
]
