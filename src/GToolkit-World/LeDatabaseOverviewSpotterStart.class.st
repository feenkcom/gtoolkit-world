Class {
	#name : #LeDatabaseOverviewSpotterStart,
	#superclass : #Object,
	#instVars : [
		'databaseProvider'
	],
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
LeDatabaseOverviewSpotterStart >> database [
	<return: #LeDatabase>
	^ self databaseProvider database
]

{ #category : #accessing }
LeDatabaseOverviewSpotterStart >> databaseProvider [
	^ databaseProvider
]

{ #category : #accessing }
LeDatabaseOverviewSpotterStart >> databaseProvider: anObject [
	"Database provider is an object that understand #database"

	databaseProvider := anObject
]

{ #category : #searching }
LeDatabaseOverviewSpotterStart >> gtSpotterForPagesByContentFor: aSearch [
	<gtSearch>
	^ aSearch explicit
		priority: 23;
		title: 'Page contents';
		search: [ :aContext | self database asyncPagesContainingText: aContext searchQuery ];
		itemName: #spotterItemName
]

{ #category : #searching }
LeDatabaseOverviewSpotterStart >> gtSpotterForPagesFor: aSearch [
	<gtSearch>
	^ aSearch explicit
		title: 'Named pages';
		priority: 1;
		search: [ :aContext | self database asyncPagesForWord: aContext searchQuery ];
		itemName: #title;
		wantsToDisplayOnEmptyQuery: true
]

{ #category : #printing }
LeDatabaseOverviewSpotterStart >> printOn: aStream [
	aStream nextPutAll: 'Spotter'
]
