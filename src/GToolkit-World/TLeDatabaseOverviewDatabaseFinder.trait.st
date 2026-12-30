Trait {
	#name : #TLeDatabaseOverviewDatabaseFinder,
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
TLeDatabaseOverviewDatabaseFinder >> database [
	<return: #LeDatabase>
	^ self explicitRequirement
]

{ #category : #accessing }
TLeDatabaseOverviewDatabaseFinder >> registry [
	<return: #LeLogicalDatabase>
	^ LeDatabasesRegistry uniqueInstance defaultLogicalDatabase
]
