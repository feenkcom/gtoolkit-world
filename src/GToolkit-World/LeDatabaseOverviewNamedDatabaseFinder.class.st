Class {
	#name : #LeDatabaseOverviewNamedDatabaseFinder,
	#superclass : #Object,
	#traits : 'TLeDatabaseOverviewDatabaseFinder',
	#classTraits : 'TLeDatabaseOverviewDatabaseFinder classTrait',
	#instVars : [
		'databaseName'
	],
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
LeDatabaseOverviewNamedDatabaseFinder >> database [
	<return: #LeDatabase>
	^ self registry databaseNamed: self databaseName
]

{ #category : #accessing }
LeDatabaseOverviewNamedDatabaseFinder >> databaseName [
	^ databaseName
]

{ #category : #accessing }
LeDatabaseOverviewNamedDatabaseFinder >> databaseName: aLeDatabaseName [
	databaseName := aLeDatabaseName
]
