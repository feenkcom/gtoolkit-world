Trait {
	#name : #TLeDatabaseOverviewPageFinder,
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
TLeDatabaseOverviewPageFinder >> pageIn: aLeDatabase [
	<return: #LePage or: nil>
	^ self explicitRequirement
]
