Class {
	#name : #LeDatabaseOverviewPrimaryDatabaseFinder,
	#superclass : #Object,
	#traits : 'TLeDatabaseOverviewDatabaseFinder',
	#classTraits : 'TLeDatabaseOverviewDatabaseFinder classTrait',
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
LeDatabaseOverviewPrimaryDatabaseFinder >> database [
	<return: #LeDatabase>
	^ self registry primaryDB
]
