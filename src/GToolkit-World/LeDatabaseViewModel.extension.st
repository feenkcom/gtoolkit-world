Extension { #name : #LeDatabaseViewModel }

{ #category : #'*GToolkit-World' }
LeDatabaseViewModel >> asHomeDatabaseElement [
	^ LeDatabaseOverviewCard new
		databaseFinder: self;
		definingMethod: (GtPhlowDefiningMethodsCollector forContext: thisContext) collect;
		asElement
]
