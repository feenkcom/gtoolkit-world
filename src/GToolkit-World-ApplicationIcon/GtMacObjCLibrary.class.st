"
I am the boundary to the Objective-C runtime of macOS. I look up classes and selectors and send messages with objc_msgSend, with one method per C signature that is needed.
"
Class {
	#name : #GtMacObjCLibrary,
	#superclass : #FFILibrary,
	#category : #'GToolkit-World-ApplicationIcon-MacOS'
}

{ #category : #objects }
GtMacObjCLibrary >> alloc: aClassName init: anInitSelectorName with: anArgument [
	^ self
		send: anInitSelectorName
		to: (self send: 'alloc' to: (self classNamed: aClassName))
		with: anArgument
]

{ #category : #objects }
GtMacObjCLibrary >> alloc: aClassName init: anInitSelectorName withBytes: aByteArray [
	^ self
		send: anInitSelectorName
		to: (self send: 'alloc' to: (self classNamed: aClassName))
		withBytes: aByteArray
]

{ #category : #accessing }
GtMacObjCLibrary >> classNamed: aString [
	| aClass |
	aClass := self lookupClass: aString.
	aClass isNull ifTrue: [ self error: 'Objective-C class not found: ' , aString ].
	^ aClass
]

{ #category : #'private - ffi' }
GtMacObjCLibrary >> lookupClass: aString [
	^ self ffiCall: #(void #* objc_lookUpClass #(String aString))
]

{ #category : #'private - ffi' }
GtMacObjCLibrary >> lookupSelector: aString [
	^ self ffiCall: #(void #* sel_registerName #(String aString))
]

{ #category : #'accessing platform' }
GtMacObjCLibrary >> macLibraryName [
	^ 'libobjc.dylib'
]

{ #category : #'private - ffi' }
GtMacObjCLibrary >> msgSend: aReceiver selector: aSelector [
	^ self
		ffiCall: #(void #* objc_msgSend #(void #* aReceiver #, void #* aSelector))
]

{ #category : #'private - ffi' }
GtMacObjCLibrary >> msgSend: aReceiver selector: aSelector with: anArgument [
	^ self
		ffiCall: #(void #* objc_msgSend #(void #* aReceiver #, void #* aSelector #, void #* anArgument))
]

{ #category : #'private - ffi' }
GtMacObjCLibrary >> msgSend: aReceiver selector: aSelector with: aFirstArgument with: aSecondArgument withBoolean: aBoolean [
	^ self
		ffiCall: #(void #* objc_msgSend #(void #* aReceiver #, void #* aSelector #, void #* aFirstArgument #, void #* aSecondArgument #, bool aBoolean))
]

{ #category : #'private - ffi' }
GtMacObjCLibrary >> msgSend: aReceiver selector: aSelector withBytes: aByteArray length: anInteger [
	^ self
		ffiCall: #(void #* objc_msgSend #(void #* aReceiver #, void #* aSelector #, void #* aByteArray #, size_t anInteger))
]

{ #category : #objects }
GtMacObjCLibrary >> release: anObject [
	self send: 'release' to: anObject
]

{ #category : #sending }
GtMacObjCLibrary >> send: aSelectorName to: aReceiver [
	^ self msgSend: aReceiver selector: (self lookupSelector: aSelectorName)
]

{ #category : #sending }
GtMacObjCLibrary >> send: aSelectorName to: aReceiver with: anArgument [
	^ self
		msgSend: aReceiver
		selector: (self lookupSelector: aSelectorName)
		with: anArgument
]

{ #category : #sending }
GtMacObjCLibrary >> send: aSelectorName to: aReceiver with: aFirstArgument with: aSecondArgument withBoolean: aBoolean [
	^ self
		msgSend: aReceiver
		selector: (self lookupSelector: aSelectorName)
		with: aFirstArgument
		with: aSecondArgument
		withBoolean: aBoolean
]

{ #category : #sending }
GtMacObjCLibrary >> send: aSelectorName to: aReceiver withBytes: aByteArray [
	^ self
		msgSend: aReceiver
		selector: (self lookupSelector: aSelectorName)
		withBytes: aByteArray
		length: aByteArray size
]
