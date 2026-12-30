Class {
	#name : #LeDatabaseOverviewNamedPageFinder,
	#superclass : #Object,
	#traits : 'TLeDatabaseOverviewPageFinder',
	#classTraits : 'TLeDatabaseOverviewPageFinder classTrait',
	#instVars : [
		'pageName'
	],
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
LeDatabaseOverviewNamedPageFinder >> pageIn: aLeDatabase [
	<return: #LePage>
	^ aLeDatabase pageNamed: self pageName
]

{ #category : #'as yet unclassified' }
LeDatabaseOverviewNamedPageFinder >> pageName [
	^ pageName
]

{ #category : #accessing }
LeDatabaseOverviewNamedPageFinder >> pageName: anObject [
	pageName := anObject
]
