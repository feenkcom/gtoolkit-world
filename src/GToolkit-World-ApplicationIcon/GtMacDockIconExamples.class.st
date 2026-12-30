"
I show the GlamorousToolkit icon in the macOS Dock: how it is built from a recoloring, read from the .icns file of the app bundle and turned into an NSImage. The examples that read the app bundle or call AppKit answer nil on other platforms than macOS.
"
Class {
	#name : #GtMacDockIconExamples,
	#superclass : #Object,
	#category : #'GToolkit-World-ApplicationIcon-Examples'
}

{ #category : #'examples - macOS' }
GtMacDockIconExamples >> blueBackgroundBundleDockIcon [
	<gtExample>
	| anIcon aForm |
	OSPlatform current isMacOS ifFalse: [ ^ nil ].
	anIcon := (GtMacDockIcon backgroundColor: Color blue)
			baseForm: self bundleIconForm.
	aForm := anIcon recoloredForm.
	self assert: (aForm colorAt: 256 @ 256) equals: Color blue.
	self assert: (aForm colorAt: 0 @ 0) isTransparent.
	^ anIcon
]

{ #category : #'examples - dock icon' }
GtMacDockIconExamples >> blueBackgroundDockIconOfSample [
	<gtExample>
	<return: #GtMacDockIcon>
	| anIcon |
	anIcon := (GtMacDockIcon backgroundColor: Color blue)
			baseForm: self recoloringExamples sampleIconForm.
	self
		assert: anIcon recoloring class
		equals: GtApplicationIconBackgroundRecoloring.
	self assert: anIcon recoloring backgroundColor equals: Color blue.
	self assert: anIcon recoloring foregroundColor equals: Color black.
	self
		assert: anIcon printString
		equals: 'a GtMacDockIcon (blue background, black foreground)'.
	self
		assert: anIcon recoloredForm bits
		equals: self recoloringExamples blueBackgroundRecoloredSample bits.
	^ anIcon
]

{ #category : #'examples - macOS' }
GtMacDockIconExamples >> bundleIconForm [
	<gtExample>
	| aForm |
	OSPlatform current isMacOS ifFalse: [ ^ nil ].
	aForm := GtMacApplication new bundleIconForm.
	self assert: aForm extent equals: 512 @ 512.
	self assert: (aForm colorAt: 256 @ 256) equals: Color white.
	self assert: (aForm colorAt: 0 @ 0) isTransparent.
	^ aForm
]

{ #category : #private }
GtMacDockIconExamples >> icnsBytesOfType: aType png: aByteArray [
	^ ByteArray
		streamContents: [ :aStream | 
			aStream
				nextPutAll: 'icns' asByteArray;
				nextPutAll: (aByteArray size + 16 asByteArrayOfSize: 4);
				nextPutAll: aType asByteArray;
				nextPutAll: (aByteArray size + 8 asByteArrayOfSize: 4);
				nextPutAll: aByteArray ]
]

{ #category : #'examples - icon family' }
GtMacDockIconExamples >> iconFamilyOfSample [
	<gtExample>
	<return: #GtMacIconFamily>
	| aSample aPng aFamily |
	aSample := self recoloringExamples sampleIconForm.
	aPng := ByteArray
			streamContents: [ :aStream | PNGReadWriter putForm: aSample onStream: aStream ].
	aFamily := GtMacIconFamily fromBytes: (self icnsBytesOfType: 'ic09' png: aPng).
	self assert: aFamily types asArray equals: #('ic09').
	self assert: (aFamily bytesAt: 'ic09') equals: aPng.
	self assert: (aFamily formAt: 'ic09') bits equals: aSample bits.
	^ aFamily
]

{ #category : #'examples - icon family' }
GtMacDockIconExamples >> notAnIconFamily [
	<gtExample>
	<return: #Error>
	| anError |
	anError := [ GtMacIconFamily fromBytes: #[1 2 3 4 0 0 0 8].
		nil ] on: Error do: [ :e | e ].
	self assert: anError messageText equals: 'Not an .icns file'.
	^ anError
]

{ #category : #'examples - macOS' }
GtMacDockIconExamples >> nsImageOfSampleForm [
	<gtExample>
	| anImage |
	OSPlatform current isMacOS ifFalse: [ ^ nil ].
	anImage := GtMacNSImage fromForm: self recoloringExamples sampleIconForm.
	self assert: anImage isDisposed not.
	anImage dispose.
	self assert: anImage isDisposed.
	^ anImage
]

{ #category : #accessing }
GtMacDockIconExamples >> recoloringExamples [
	^ GtApplicationIconRecoloringExamples new
]

{ #category : #'examples - dock icon' }
GtMacDockIconExamples >> redTintDockIconOfSample [
	<gtExample>
	<return: #GtMacDockIcon>
	| anIcon |
	anIcon := (GtMacDockIcon tintColor: Color red)
			baseForm: self recoloringExamples sampleIconForm.
	self assert: anIcon recoloring class equals: GtApplicationIconTintRecoloring.
	self assert: anIcon recoloring tintColor equals: Color red.
	self assert: anIcon printString equals: 'a GtMacDockIcon (red tint at 65%)'.
	^ anIcon
]

{ #category : #'examples - icon family' }
GtMacDockIconExamples >> truncatedIconFamily [
	<gtExample>
	<return: #Error>
	| aBytes anError |
	aBytes := ByteArray
			streamContents: [ :aStream | 
				aStream
					nextPutAll: 'icns' asByteArray;
					nextPutAll: (18 asByteArrayOfSize: 4);
					nextPutAll: 'ic09' asByteArray;
					nextPutAll: (100 asByteArrayOfSize: 4);
					nextPutAll: #[1 2] ].
	anError := [ GtMacIconFamily fromBytes: aBytes.
		nil ] on: Error do: [ :e | e ].
	self assert: anError messageText equals: 'Truncated .icns entry ic09'.
	^ anError
]

{ #category : #'examples - dock icon' }
GtMacDockIconExamples >> whiteOnBlackDockIconOfSample [
	<gtExample>
	<return: #GtMacDockIcon>
	| anIcon aForm |
	anIcon := (GtMacDockIcon
			backgroundColor: Color black
			foregroundColor: Color white)
			baseForm: self recoloringExamples sampleIconForm.
	aForm := anIcon recoloredForm.
	self assert: (aForm colorAt: 0 @ 0) equals: Color black.
	self assert: (aForm colorAt: 1 @ 0) equals: Color white.
	self assert: (aForm colorAt: 5 @ 0) equals: (Color black alpha: 0.2).
	^ anIcon
]
