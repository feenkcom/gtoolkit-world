Class {
	#name : #LeDatabaseOverviewExplicitPageFinder,
	#superclass : #Object,
	#traits : 'TLeDatabaseOverviewPageFinder',
	#classTraits : 'TLeDatabaseOverviewPageFinder classTrait',
	#instVars : [
		'page'
	],
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
LeDatabaseOverviewExplicitPageFinder >> page [
	<return: #LePage>
	^ page
]

{ #category : #accessing }
LeDatabaseOverviewExplicitPageFinder >> page: aLePage [
	page := aLePage
]

{ #category : #accessing }
LeDatabaseOverviewExplicitPageFinder >> pageIn: aLeDatabase [
	<return: #LePage>
	^ page
]
