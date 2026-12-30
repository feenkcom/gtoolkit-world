"
I wrap an NSImage that I own, made from a form through PNG bytes. Send me #dispose when the image is no longer needed. My handle is only valid in the session that created me.
"
Class {
	#name : #GtMacNSImage,
	#superclass : #Object,
	#instVars : [
		'handle'
	],
	#category : #'GToolkit-World-ApplicationIcon-MacOS'
}

{ #category : #'instance creation' }
GtMacNSImage class >> fromForm: aForm [
	^ self fromPngBytes: (self pngBytesOf: aForm)
]

{ #category : #'instance creation' }
GtMacNSImage class >> fromPngBytes: aByteArray [
	| objc aData |
	objc := GtMacObjCLibrary uniqueInstance.
	aData := objc
			alloc: 'NSData'
			init: 'initWithBytes:length:'
			withBytes: aByteArray.
	^ [ self
		owning: (objc
				alloc: 'NSImage'
				init: 'initWithData:'
				with: aData) ] ensure: [ objc release: aData ]
]

{ #category : #'instance creation' }
GtMacNSImage class >> owning: anNSImage [
	anNSImage isNull ifTrue: [ self error: 'No NSImage' ].
	^ self new setHandle: anNSImage
]

{ #category : #private }
GtMacNSImage class >> pngBytesOf: aForm [
	| aFile |
	aFile := FileLocator temp / ('gt-dock-icon-' , UUID new asString , '.png').
	^ [ SkiaImage
		fromForm: aForm
		during: [ :anImage | anImage savePng: aFile fullName ].
	aFile binaryReadStreamDo: [ :aStream | aStream upToEnd ] ]
		ensure: [ aFile ensureDelete ]
]

{ #category : #disposing }
GtMacNSImage >> dispose [
	self isDisposed ifTrue: [ ^ self ].
	self objc release: handle.
	handle := ExternalAddress null
]

{ #category : #accessing }
GtMacNSImage >> handle [
	^ handle
]

{ #category : #testing }
GtMacNSImage >> isDisposed [
	^ handle isNull
]

{ #category : #private }
GtMacNSImage >> objc [
	^ GtMacObjCLibrary uniqueInstance
]

{ #category : #private }
GtMacNSImage >> setHandle: anNSImage [
	handle := anNSImage
]
