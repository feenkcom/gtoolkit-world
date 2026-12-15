Extension { #name : #GtExampleGroup }

{ #category : #'*GToolkit-Extensions' }
GtExampleGroup >> buildButtonsContainer: aButtonsContainer listWidget: anElement [
	aButtonsContainer removeChildren.
	aButtonsContainer addChild: (BrButton new 
		aptitude: BrGlamorousButtonWithLabelAptitude; beSmallSize; 
		label: self numberOfExamples asString, ' examples ';
		action: [ anElement children anyOne items: (self examples sorted: GtMethodsSortFunction new) ]).
	aButtonsContainer addChild: (BrButton new 
		aptitude: BrGlamorousButtonWithLabelAptitude; beSmallSize; 
		label: self numberOfResults asString, ' executed ';
		action: [ anElement children anyOne items: (self executedExamples sorted: GtMethodsSortFunction new) ]).
	aButtonsContainer addChild: (BrButton new 
		aptitude: BrGlamorousButtonWithLabelAptitude; beSmallSize; 
		label: self numberOfSuccesses asString, ' successes ';
		action: [ anElement children anyOne items: (self successfulExamples sorted: GtMethodsSortFunction new) ]).
	aButtonsContainer addChild: (BrButton new 
		aptitude: BrGlamorousButtonWithLabelAptitude; beSmallSize; 
		label: self numberOfFailures asString, ' failures ';
		action: [ anElement children anyOne items: (self failedExamples sorted: GtMethodsSortFunction new) ]).
	aButtonsContainer addChild: (BrButton new 
		aptitude: BrGlamorousButtonWithLabelAptitude; beSmallSize; 
		label: self numberOfErrors asString, ' errors ';
		action: [ anElement children anyOne items: (self erroredExamples sorted: GtMethodsSortFunction new) ]).
	aButtonsContainer addChild: (BrButton new 
		aptitude: BrGlamorousButtonWithLabelAptitude; beSmallSize; 
		label: (self numberOfExamples - self numberOfResults) asString, ' skipped ';
		action: [ anElement children anyOne items: (self skippedExamples sorted: GtMethodsSortFunction new) ]).
]

{ #category : #'*GToolkit-Extensions' }
GtExampleGroup >> buildListViewFor: aView [
	| aListView |
	aListView := aView columnedList
			title: 'Examples List';
			priority: 11;
			items: [ self examples sorted: GtMethodsSortFunction new ];
			column: '' translated
				do: [ :aColumn | 
					aColumn
						width: 24;
						cellStencil: [ BlElement new
								size: 14 @ 14;
								padding: (BlInsets top: 3 bottom: 3);
								margin: (BlInsets top: 3 bottom: 3);
								addAptitude: (GtPhlowLabelTooltipAptitude2 text: 'Click to run example');
								when: BlClickEvent
									do: [ :anEvent | 
										anEvent currentTarget userData
											at: #example
											ifPresent: [ :anExample | 
												anEvent consumed: true.
												[ anExample run.
												anEvent currentTarget phlow
													selectObject: anExample result returnValue ] asAsyncPromise ]
											ifAbsent: [  "do nothing" ] ] ];
						dataBinder: [ :aLabel :anExample :aRowIndex :aRowHolder :aCellIndex | 
							| aHandler |
							aLabel userData
								at: #exampleAnnouncementHandler_buildListViewFor_Status
								ifPresent: [ :anOldHandler | 
									aLabel userData
										at: #example
										ifPresent: [ :anOldExample | anOldExample announcer unsubscribe: anOldHandler ]
										ifAbsent: [  "do nothing" ] ]
								ifAbsent: [  "do nothing" ].

							aHandler := GtExampleColorHandler new element: aLabel.
							aLabel userData
								at: #exampleAnnouncementHandler_buildListViewFor_Status
								put: aHandler.

							anExample announcer weak
								when: GtExampleExecuted
								send: #onAnnouncement:
								to: aHandler.

							aLabel background: anExample color.
							aLabel userData at: #example put: anExample ] ];
			column: 'Class' translated
				text: [ :eachExample :anIndex | eachExample example classLabel ];
			column: 'Selector' translated
				text: [ :eachExample :anIndex | eachExample example selector asString ];
			column: 'Result' translated
				do: [ :aColumn | 
					aColumn
						cellStencil: [ BrLabel new
								aptitude: BrGlamorousListLabelAptitude;
								addAptitude: (GtPhlowLabelTooltipAptitude2 text: 'Click to display result details');
								fitContent;
								when: BlClickEvent
									do: [ :anEvent | 
										anEvent currentTarget userData
											at: #example
											ifPresent: [ :anExample | 
												anExample hasResult
													ifTrue: [ | aResult |
														aResult := anExample result returnValue.
														(aResult isKindOf: BlElement) ifTrue: [ aResult removeFromParent ].
														anEvent currentTarget phlow spawnObject: aResult.
														anEvent consumed: true ] ]
											ifAbsent: [  "do nothing" ] ] ];
						dataBinder: [ :aLabel :anExample :aRowIndex :aRowHolder :aCellIndex | 
							| aHandler |
							aLabel userData
								at: #exampleAnnouncementHandler_buildListViewFor_Result
								ifPresent: [ :anOldHandler | 
									aLabel userData
										at: #example
										ifPresent: [ :anOldExample | anOldExample announcer unsubscribe: anOldHandler ]
										ifAbsent: [  "do nothing" ] ]
								ifAbsent: [  "do nothing" ].

							aHandler := GtExampleLabelTextHandler new element: aLabel.
							aLabel userData
								at: #exampleAnnouncementHandler_buildListViewFor_Result
								put: aHandler.

							anExample announcer weak
								when: GtExampleExecuted
								send: #onAnnouncement:
								to: aHandler.

							aLabel text: anExample resultOrErrorName asRopedText.
							aLabel userData at: #example put: anExample ] ].
	^ aListView
]

{ #category : #'*GToolkit-Extensions' }
GtExampleGroup >> gtExamplesFor: aView context: aPhlowContext [
	<gtView>
	| anExampleViewModel |
	anExampleViewModel := GtPharoCoderUIUtility
			exampleViewModelCachedAs: #exampleViewModelHandler_gtExamplesForContext
			inPhlowContext: aPhlowContext.

	anExampleViewModel pharoExampleSuite stream: self examples asAsyncStream.

	^ aView explicit
		title: 'List';
		priority: 11;
		actionStencil: [ :aBrTab | 
			GtPharoCoderUIUtility newExamplesDropdownButtonForViewModel: anExampleViewModel ];
		actionUpdateButtonTooltip: 'Update example list';
		stencil: [ | aContainer aButtonsContainer aListView |
			aContainer := BlElement new
					layout: BlLinearLayout vertical;
					constraintsDo: [ :c | 
						c padding: (BlInsets all: 3).
						c horizontal matchParent.
						c vertical matchParent ].
			aButtonsContainer := BlElement new
					layout: (BlLinearLayout horizontal cellSpacing: 3);
					constraintsDo: [ :c | 
						c padding: (BlInsets all: 3).
						c horizontal fitContent.
						c vertical fitContent.
						c linear horizontal alignCenter ].
			aContainer addChild: aButtonsContainer.
			aListView := self buildListViewFor: aView.
			aListView
				asElementDo: [ :anElement | 
					| aBuilder anUpdater |
					aBuilder := [ self
							buildButtonsContainer: aButtonsContainer
							listWidget: anElement ].
					anUpdater := BrElementUpdater new
							element: anElement;
							action: (MessageSend receiver: aBuilder selector: #value).

					anElement userData
						at: #exampleAnnouncementHandler_gtExamplesFor
						put: anUpdater.

					self announcer weak
						when: GtExamplesExecuted , GtExampleExecuted
						send: #requestUpdate
						to: anUpdater.
					aContainer addChild: anElement.
					self buildButtonsContainer: aButtonsContainer listWidget: anElement ].
			aContainer ]
]

{ #category : #'*GToolkit-Extensions' }
GtExampleGroup >> gtExpandableExamplesFor: aView context: aPhlowContext [
	<gtView>
	| anExampleViewModel |
	anExampleViewModel := GtPharoCoderUIUtility
			exampleViewModelCachedAs: #exampleViewModelHandler_gtExamplesForContext
			inPhlowContext: aPhlowContext.

	anExampleViewModel pharoExampleSuite stream: self examples asAsyncStream.

	^ aView explicit
		title: 'Methods';
		priority: 1;
		stencil: [ GtExampleGroupCoder new
				forItems: (self examples sorted: GtMethodsSortFunction new) ];
		actionStencil: [ :aBrTab | 
			GtPharoCoderUIUtility newExamplesDropdownButtonForViewModel: anExampleViewModel ]
]
