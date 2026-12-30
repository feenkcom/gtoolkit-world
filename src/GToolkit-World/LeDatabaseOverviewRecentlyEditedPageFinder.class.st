Class {
	#name : #LeDatabaseOverviewRecentlyEditedPageFinder,
	#superclass : #Object,
	#traits : 'TLeDatabaseOverviewPageFinder',
	#classTraits : 'TLeDatabaseOverviewPageFinder classTrait',
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
LeDatabaseOverviewRecentlyEditedPageFinder >> pageIn: aLeDatabase [
	<return: #LePage or: nil>
	^ aLeDatabase dailyNotesGroup
		ifNotEmpty: [ :aCollection | aCollection first children first ]
		ifEmpty: [ nil ]
]
