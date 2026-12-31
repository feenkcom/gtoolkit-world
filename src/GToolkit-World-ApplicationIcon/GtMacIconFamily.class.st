"
I am the contents of a macOS .icns file (an icon family): one entry of bytes per icon type, such as 'ic09' (a 512x512 PNG) or 'ic10' (a 1024x1024 PNG). I read the file in Smalltalk, without AppKit.
"
Class {
	#name : #GtMacIconFamily,
	#superclass : #Object,
	#instVars : [
		'entries'
	],
	#category : #'GToolkit-World-ApplicationIcon-MacOS'
}

{ #category : #'instance creation' }
GtMacIconFamily class >> fromBytes: aByteArray [
	| aStream aSize someEntries |
	aStream := aByteArray readStream.
	(aByteArray size >= 8 and: [ (aStream next: 4) asString = 'icns' ])
		ifFalse: [ self error: 'Not an .icns file' ].
	aSize := (aStream next: 4) asInteger.
	(aSize between: 8 and: aByteArray size)
		ifFalse: [ self error: 'Truncated .icns file' ].
	someEntries := OrderedDictionary new.
	[ aStream position < aSize ]
		whileTrue: [ | aType aLength |
			aSize - aStream position < 8 ifTrue: [ self error: 'Truncated .icns file' ].
			aType := (aStream next: 4) asString.
			aLength := (aStream next: 4) asInteger.
			(aLength between: 8 and: aSize - aStream position + 8)
				ifFalse: [ self error: 'Truncated .icns entry ' , aType ].
			someEntries at: aType put: (aStream next: aLength - 8) ].
	^ self new setEntries: someEntries
]

{ #category : #'instance creation' }
GtMacIconFamily class >> fromFile: aFileReference [
	^ self
		fromBytes: (aFileReference asFileReference
				binaryReadStreamDo: [ :aStream | aStream upToEnd ])
]

{ #category : #accessing }
GtMacIconFamily >> bytesAt: aType [
	^ entries at: aType ifAbsent: [ self error: 'No icon of type ' , aType ]
]

{ #category : #accessing }
GtMacIconFamily >> formAt: aType [
	^ PNGReadWriter formFromStream: (self bytesAt: aType) readStream
]

{ #category : #views }
GtMacIconFamily >> gtEntriesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Entries';
		priority: 1;
		question: 'Which icon types does the file contain, and how large is each?';
		items: [ entries associations ];
		column: 'Type' text: [ :each | each key ];
		column: 'Bytes' text: [ :each | each value size ]
]

{ #category : #private }
GtMacIconFamily >> setEntries: aDictionary [
	entries := aDictionary
]

{ #category : #accessing }
GtMacIconFamily >> types [
	^ entries keys
]
