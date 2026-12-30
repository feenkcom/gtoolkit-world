"
I represent the running NSApplication of the GlamorousToolkit.app bundle. I read the icon of the bundle from its .icns file and set or reset the icon of the application in the Dock and in the application switcher. The icon is set on the main thread, as AppKit requires.
"
Class {
	#name : #GtMacApplication,
	#superclass : #Object,
	#category : #'GToolkit-World-ApplicationIcon-MacOS'
}

{ #category : #'accessing bundle' }
GtMacApplication >> bundleIconFile [
	^ (self resourcesDirectory filesMatching: '*.icns')
		ifEmpty: [ self error: 'No .icns file in ' , self resourcesDirectory fullName ]
		ifNotEmpty: [ :theFiles | theFiles first ]
]

{ #category : #'accessing bundle' }
GtMacApplication >> bundleIconForm [
	^ (GtMacIconFamily fromFile: self bundleIconFile) formAt: self dockIconType
]

{ #category : #'accessing bundle' }
GtMacApplication >> dockIconType [
	^ 'ic09'
]

{ #category : #accessing }
GtMacApplication >> handle [
	^ self objc
		send: 'sharedApplication'
		to: (self objc classNamed: 'NSApplication')
]

{ #category : #'accessing icon' }
GtMacApplication >> iconImage: aGtMacNSImage [
	self setIconImageOnMainThread: aGtMacNSImage handle
]

{ #category : #private }
GtMacApplication >> objc [
	^ GtMacObjCLibrary uniqueInstance
]

{ #category : #'accessing icon' }
GtMacApplication >> resetIcon [
	self setIconImageOnMainThread: ExternalAddress null
]

{ #category : #'accessing bundle' }
GtMacApplication >> resourcesDirectory [
	^ FileLocator vmBinary asFileReference parent parent / 'Resources'
]

{ #category : #private }
GtMacApplication >> setIconImageOnMainThread: anNSImage [
	self objc
		send: 'performSelectorOnMainThread:withObject:waitUntilDone:'
		to: self handle
		with: (self objc lookupSelector: 'setApplicationIconImage:')
		with: anNSImage
		withBoolean: false
]
