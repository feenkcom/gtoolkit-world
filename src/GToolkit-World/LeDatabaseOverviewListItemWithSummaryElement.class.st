Class {
	#name : #LeDatabaseOverviewListItemWithSummaryElement,
	#superclass : #LeDatabaseOverviewListItemElement,
	#category : #'GToolkit-World-Helpers'
}

{ #category : #accessing }
LeDatabaseOverviewListItemWithSummaryElement >> newCandidateLabel [
	^ LePageTitleAndSummaryElement new
		hFitContent;
		vFitContent;
		addAptitude: LeDatabaseOverviewListItemAptitude;
		margin: (BlInsets all: 0)
]

{ #category : #accessing }
LeDatabaseOverviewListItemWithSummaryElement >> onItemChanged [
	label contentViewModel: self item asContentUIModel
]
