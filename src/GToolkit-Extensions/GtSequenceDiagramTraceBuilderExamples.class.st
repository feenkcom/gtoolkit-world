Class {
	#name : #GtSequenceDiagramTraceBuilderExamples,
	#superclass : #Object,
	#category : #'GToolkit-Extensions-Visualization'
}

{ #category : #support }
GtSequenceDiagramTraceBuilderExamples >> builder [
	^ GtSequenceDiagramTraceBuilder new
		classes: {GtSequenceDiagramTraceFixture};
		yourself
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> builderSelfTrace [
	<gtExample>
	| recorderClasses fixtureClass aRecorder aBuilder aFixture aTrace aCapture aScriptSetup aProjection |
	recorderClasses := {GtSequenceDiagramTraceBuilder.
			GtSequenceDiagramTrace}.
	fixtureClass := GtSequenceDiagramTraceFixture.
	aRecorder := GtSequenceDiagramTraceBuilder new
			classes: recorderClasses;
			captureResults: true;
			yourself.
	aBuilder := GtSequenceDiagramTraceBuilder new
			classes: {fixtureClass};
			yourself.
	aFixture := fixtureClass new.
	aTrace := aRecorder
			recordDuring: [ | workloadTrace |
				workloadTrace := aBuilder
						recordDuring: [ aFixture answer.
							fixtureClass classAnswer ].
				workloadTrace diagram.
				workloadTrace ].
	self assert: aTrace completed.
	self
		assert: (aTrace result roots collect: [ :each | each method selector ])
		equals: #(answer classAnswer).
	self assert: aTrace result roots last receiver == fixtureClass.
	self
		assert: aTrace result roots last method methodClass == fixtureClass classSide.
	self assert: aTrace result diagram messages first name equals: 'answer'.
	self
		assert: (aTrace roots collect: [ :each | each method selector ])
		equals: #(recordDuring: diagram).
	aCapture := aTrace roots first.
	self assert: aCapture receiver == aBuilder.
	self assert: aCapture result == aTrace result.
	self
		assert: (aCapture children
				anySatisfy: [ :each | each method selector = #selectedSelectorsByBehavior ]).
	aScriptSetup := aCapture children
			detect: [ :each | each method selector = #script: ].
	self assert: aScriptSetup receiver == aTrace result.
	self assert: aScriptSetup outcome equals: #returned.
	aProjection := aTrace roots second children
			detect: [ :each | each method selector = #buildDiagram ].
	self assert: aProjection result == aTrace result diagram.
	self
		assert: (aProjection children
				anySatisfy: [ :each | each method selector = #messageFor:from:participants:orderedIn: ]).
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> capturedNilResult [
	<gtExample>
	| aFixture aBuilder aTrace aNextTrace anActivation contextRows resultRow |
	aFixture := GtSequenceDiagramTraceFixture new.
	aBuilder := self builder.
	aTrace := aBuilder recordDuring: [ aFixture evaluate: [ nil ] ].
	aBuilder captureResults: false.
	aNextTrace := aBuilder recordDuring: [ aFixture evaluate: [ 42 ] ].
	self assert: aNextTrace result equals: 42.
	self assert: aNextTrace roots first hasCapturedResult not.
	anActivation := aTrace roots first.
	self assert: anActivation outcome equals: #returned.
	self assert: anActivation hasCapturedResult.
	self assert: anActivation result isNil.
	contextRows := (anActivation gtCallContextFor: GtPhlowView empty)
			phlowDetailRows.
	resultRow := contextRows detect: [ :each | each name = 'Captured result' ].
	self assert: resultRow valueComputation value isNil.
	self assert: (resultRow textComputation value: nil) asString equals: 'nil'.
	^ anActivation
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> caughtExceptionTrace [
	<gtExample>
	| aCaller aPartner aTrace aRoot anUnwoundCall aLaterCall someSignals aRootMessage aFailedMessage |
	aCaller := GtSequenceDiagramTraceFixture new.
	aPartner := GtSequenceDiagramTraceFixture new.
	aTrace := self builder recordDuring: [ aCaller recoverWith: aPartner ].
	aRoot := aTrace activations first.
	self assert: aTrace completed.
	self assert: aTrace result equals: 40.
	self assert: aRoot children size equals: 2.
	anUnwoundCall := aRoot children first.
	aLaterCall := aRoot children second.
	self assert: anUnwoundCall outcome equals: #unwound.
	self assert: aLaterCall parent == aRoot.
	self assert: aLaterCall method selector equals: #answer.
	self assert: aLaterCall outcome equals: #returned.
	someSignals := aTrace signals.
	self
		assert: (someSignals collect: #key) asArray
		equals: #(enter enter unwind enter return return).
	self
		assert: (someSignals collect: #value) asArray
		equals: {aRoot.
				anUnwoundCall.
				anUnwoundCall.
				aLaterCall.
				aLaterCall.
				aRoot}.
	aRootMessage := aTrace diagram messages first.
	aFailedMessage := aRootMessage messages first.
	self assert: aFailedMessage model == anUnwoundCall.
	self assert: aFailedMessage messages isEmpty.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> classSideTrace [
	<gtExample>
	| aTrace anActivation |
	aTrace := self builder
			recordDuring: [ GtSequenceDiagramTraceFixture classAnswer ].
	anActivation := aTrace activations first.
	self assert: anActivation receiver == GtSequenceDiagramTraceFixture.
	self
		assert: anActivation method methodClass == GtSequenceDiagramTraceFixture class.
	self assert: aTrace result equals: 41.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> conflictingMetalinkTrace [
	<gtExample>
	| aMethod aLink aFixture aTrace existingLinkRan aBuilder |
	aMethod := GtSequenceDiagramTraceFixture >> #answer.
	aBuilder := GtSequenceDiagramTraceBuilder new
			methods: {aMethod};
			yourself.
	aFixture := GtSequenceDiagramTraceFixture new.
	existingLinkRan := false.
	aLink := MetaLink new
			metaObject: [ existingLinkRan := true ];
			selector: #value;
			control: #before;
			yourself.
	[ aMethod ast link: aLink.
	aTrace := aBuilder recordDuring: [ aFixture answer ].
	self assert: existingLinkRan.
	self assert: aTrace result equals: 40.
	self assert: aTrace signals isEmpty.
	self
		assert: ((GtSequenceDiagramTraceFixture >> #answer) ast links includes: aLink) ]
		ensure: [ aLink uninstall ].
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> defaultPayloadTrace [
	<gtExample>
	| aTrace anActivation |
	aTrace := self builder
			recordDuring: [ GtSequenceDiagramTraceFixture new countdown: 0 ].
	anActivation := aTrace activations first.
	self assert: anActivation arguments isNil.
	self assert: anActivation hasCapturedResult.
	self assert: anActivation result equals: 0.
	self assert: aTrace result equals: 0.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> escapingExceptionTrace [
	<gtExample>
	| aBuilder aFixture aFailure aTrace aNextTrace aFailingMethod anUnwoundCall someSignals |
	aBuilder := self builder.
	aFixture := GtSequenceDiagramTraceFixture new.
	aFailingMethod := GtSequenceDiagramTraceFixture >> #fails.
	[ aBuilder recordDuring: [ aFixture fails ] ]
		on: Error
		do: [ :anError | aFailure := anError ].
	self assert: aFailure isNotNil.
	self assert: aFailure messageText equals: 'Trace fixture failure'.
	aTrace := aBuilder lastTrace.
	self assert: aTrace completed not.
	anUnwoundCall := aTrace activations first.
	self assert: anUnwoundCall outcome equals: #unwound.
	self assert: anUnwoundCall hasCapturedResult not.
	self assert: (GtSequenceDiagramTraceProbe isInstalledOn: aFailingMethod) not.
	aNextTrace := aBuilder recordDuring: [ aFixture answer ].
	self assert: aNextTrace completed.
	self assert: aNextTrace result equals: 40.
	self assert: aNextTrace activations size equals: 1.
	someSignals := aTrace signals.
	self assert: (someSignals collect: #key) asArray equals: #(enter unwind).
	self
		assert: (someSignals collect: #value) asArray
		equals: {anUnwoundCall.
				anUnwoundCall}.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> executionActorScript [
	<gtExample>
	| aFixture aScript aTrace aDiagram anActor someHeaders anActorElement anObjectHeader aButton openedObjects |
	aFixture := GtSequenceDiagramTraceFixture new.
	aScript := [ aFixture answer ].
	aTrace := self builder recordDuring: aScript.
	aDiagram := aTrace diagram.
	anActor := aDiagram participants first.
	self assert: anActor name equals: 'Execution'.
	self assert: anActor isTextOnly.
	self assert: anActor icon isNil.
	self assert: anActor model == aScript.
	someHeaders := aDiagram asElement computeElementChildren
			participantHeaderElements.
	anActorElement := someHeaders first.
	anObjectHeader := someHeaders second.
	anObjectHeader updateElementWithParticipant: aDiagram participants second.
	anObjectHeader forceLayout.
	anActorElement updateElementWithParticipant: anActor.
	anActorElement forceLayout.
	self assert: anActorElement children size equals: 1.
	aButton := anActorElement children first.
	self assert: (aButton isKindOf: BrButton).
	self assert: aButton label asString equals: 'Execution'.
	self assert: aButton height equals: anObjectHeader height.
	self
		assert: (aButton
				childNamed: #icon
				ifFound: #yourself
				ifNone: [ nil ]) isNil.
	self
		assert: (aButton background paint color blocResolveColorForTheme: aButton theme)
		equals: (aButton theme button fadedBackgroundColor
				blocResolveColorForTheme: aButton theme).
	openedObjects := OrderedCollection new.
	anActorElement
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | openedObjects add: anEvent object ].
	aButton children first fireEvent: BlClickEvent new.
	self assert: openedObjects asArray equals: {aScript}.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> explanatoryTraceViews [
	<gtExample>
	| aTrace aScriptView aCallsView aRoot anUnwoundCall aSignalsView someSignals anUnwindSignal aContextView contextRows aSourceView aCallerSourceView |
	aTrace := self caughtExceptionTrace.
	aScriptView := aTrace gtScriptFor: GtPhlowView empty.
	self assert: aScriptView object value == aTrace script.
	self assert: aScriptView computeForwardedView title equals: 'Source code'.

	aCallsView := aTrace gtCallsFor: GtPhlowView empty.
	aRoot := aCallsView itemsProviderComputation value first.
	anUnwoundCall := (aCallsView childrenBuilder value: aRoot) first.
	self assert: aRoot == aTrace roots first.
	self assert: anUnwoundCall parent == aRoot.

	aSignalsView := aTrace gtSignalsFor: GtPhlowView empty.
	someSignals := aSignalsView itemsProviderComputation value.
	anUnwindSignal := someSignals detect: [ :each | each key = #unwind ].
	self assert: anUnwindSignal value == anUnwoundCall.
	self
		assert: (aSignalsView transformation transformedValueFrom: anUnwindSignal selection: #())
				== anUnwoundCall.
	self
		assert: (aSignalsView columns first formatComputation value: anUnwindSignal)
		equals: (someSignals indexOf: anUnwindSignal).
	self
		assert: (aSignalsView columns last formatComputation value: anUnwindSignal)
		equals: anUnwoundCall method printString.

	aContextView := anUnwoundCall gtCallContextFor: GtPhlowView empty.
	contextRows := aContextView phlowDetailRows.
	self
		assert: (contextRows detect: [ :each | each name = 'Recorded parent' ]) valueComputation
				value == aRoot.
	self
		assert: (contextRows detect: [ :each | each name = 'Method' ]) valueComputation value
				== anUnwoundCall method.
	aSourceView := anUnwoundCall gtSourceCodeFor: GtPhlowView empty.
	self assert: aSourceView object value == anUnwoundCall method.
	self assert: aSourceView computeForwardedView title equals: 'Source'.
	aCallerSourceView := anUnwoundCall gtCallerSourceFor: GtPhlowView empty.
	self assert: aCallerSourceView object value == anUnwoundCall callerContext.
	self assert: aCallerSourceView priority < aContextView priority.
	self assert: aCallerSourceView priority < aSourceView priority.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> incrementalTrace [
	<gtExample>
	| aFixture aMethod aBuilder anOpenTrace aTrace |
	aFixture := GtSequenceDiagramTraceFixture new.
	aMethod := aFixture class >> #evaluate:.
	aBuilder := GtSequenceDiagramTraceBuilder new
			methods: {aMethod};
			yourself.
	aTrace := aBuilder
			recordDuring: [ aFixture
					evaluate: [ anOpenTrace := GtSequenceDiagramTraceScope value value.
						self assert: anOpenTrace roots first outcome equals: #entered.
						aFixture evaluate: [ 42 ].
						self
							assert: anOpenTrace roots first children first outcome
							equals: #returned ] ].
	self assert: aTrace == anOpenTrace.
	self
		assert: (aTrace signals collect: #key)
		equals: #(enter enter return return).
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> nonLocalReturnTrace [
	<gtExample>
	| aCaller aPartner aTrace aRoot anUnwoundCall someSignals |
	aCaller := GtSequenceDiagramTraceFixture new.
	aPartner := GtSequenceDiagramTraceFixture new.
	aTrace := self builder recordDuring: [ aCaller escapeThrough: aPartner ].
	aRoot := aTrace activations first.
	self assert: aTrace completed.
	self assert: aTrace result equals: #escaped.
	self assert: aRoot outcome equals: #returned.
	self assert: aRoot children size equals: 1.
	anUnwoundCall := aRoot children first.
	self assert: anUnwoundCall parent == aRoot.
	self assert: anUnwoundCall outcome equals: #unwound.
	someSignals := aTrace signals.
	self
		assert: (someSignals collect: #key) asArray
		equals: #(enter enter unwind return).
	self
		assert: (someSignals collect: #value) asArray
		equals: {aRoot.
				anUnwoundCall.
				anUnwoundCall.
				aRoot}.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> processScopedTrace [
	<gtExample>
	| aTrace aFixture aPartner aDone aPartnerResult anActivation someSignals |
	aFixture := GtSequenceDiagramTraceFixture new.
	aPartner := GtSequenceDiagramTraceFixture new.
	aDone := Semaphore new.
	aTrace := self builder
			recordDuring: [ [ [ aPartnerResult := aPartner answer ] ensure: [ aDone signal ] ] fork.
				aDone wait.
				aFixture answer ].
	self assert: aPartnerResult equals: 40.
	self assert: aTrace activations size equals: 1.
	anActivation := aTrace activations first.
	self assert: anActivation receiver == aFixture.
	someSignals := aTrace signals.
	self assert: (someSignals collect: #key) asArray equals: #(enter return).
	self
		assert: (someSignals collect: #value) asArray
		equals: {anActivation.
				anActivation}.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> recorderBookkeepingTrace [
	<gtExample>
	| fixtureClass builderClass aFixture someFixtureMethods aBuilder aTrace |
	fixtureClass := GtSequenceDiagramTraceFixture.
	builderClass := GtSequenceDiagramTraceBuilder.
	aFixture := fixtureClass new.
	someFixtureMethods := {fixtureClass >> #fails.
			fixtureClass >> #answer}.
	aBuilder := builderClass new
			classes: {builderClass};
			methods: someFixtureMethods;
			yourself.
	aTrace := aBuilder
			recordDuring: [ [ aFixture fails ]
					on: Error
					do: [ :failure | self assert: failure messageText equals: 'Trace fixture failure' ].
				aFixture answer ].
	self assert: aTrace result equals: 40.
	self
		assert: (aTrace activations collect: [ :each | each method selector ])
		equals: #(fails answer).
	self
		assert: (aTrace activations allSatisfy: [ :each | each receiver == aFixture ]).
	self
		assert: (aTrace signals collect: #key) asArray
		equals: #(enter unwind enter return).
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> recordingProbeLifecycle [
	<gtExample>
	| aFixture aMethod aBuilder aTrace aRepeatedTrace aFilteredTrace |
	aFixture := GtSequenceDiagramTraceFixture new.
	aMethod := GtSequenceDiagramTraceFixture >> #manualAnswer.
	aBuilder := GtSequenceDiagramTraceBuilder new
			methods: {aMethod};
			yourself.
	self assert: (GtSequenceDiagramTraceProbe isInstalledOn: aMethod) not.
	aTrace := aBuilder
			recordDuring: [ self assert: (GtSequenceDiagramTraceProbe isInstalledOn: aMethod).
				aFixture manualAnswer.
				aFixture answer ].
	self assert: (GtSequenceDiagramTraceProbe isInstalledOn: aMethod) not.
	self assert: aTrace completed.
	self assert: aTrace result equals: 40.
	self
		assert: (aTrace roots collect: [ :each | each method selector ])
		equals: #(manualAnswer).
	aRepeatedTrace := aBuilder recordDuring: [ aFixture manualAnswer ].
	self
		assert: (aRepeatedTrace roots collect: [ :each | each method selector ])
		equals: #(manualAnswer).
	self assert: aRepeatedTrace result equals: 42.
	self assert: (GtSequenceDiagramTraceProbe isInstalledOn: aMethod) not.
	aBuilder methods: {GtSequenceDiagramTraceFixture >> #answer}.
	aFilteredTrace := aBuilder recordDuring: [ aFixture manualAnswer ].
	self assert: aFilteredTrace activations isEmpty.
	self assert: aFilteredTrace result equals: 42.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> recursiveDiagram [
	<gtExample>
	| aTrace aDiagram aRoot aCall aResponse aLoop |
	aTrace := self recursiveTrace.
	aDiagram := aTrace diagram.
	self assert: aDiagram participants size equals: 3.
	self assert: aDiagram messages size equals: 1.
	aRoot := aDiagram messages first.
	aCall := aRoot messages first.
	aResponse := aCall messages last.
	aLoop := aCall messages first.
	self assert: aRoot sender class equals: GtSequenceDiagramActor.
	self assert: aRoot receiver == aCall sender.
	self assert: aCall sender ~~ aCall receiver.
	self assert: aCall sender name ~= aCall receiver name.
	self assert: aCall sender model == aTrace activations first receiver.
	self
		assert: aCall receiver model == aTrace activations first children first receiver.
	self assert: aLoop class equals: GtSequenceDiagramSelfMessage.
	self assert: aLoop sender == aCall receiver.
	self assert: aResponse class equals: GtSequenceDiagramResponseMessage.
	self assert: aResponse name isEmpty.
	self assert: aResponse model == aCall model.
	self assert: aResponse sender == aCall receiver.
	self assert: aResponse receiver == aCall sender.
	self assert: aCall model == aTrace activations first children first.
	^ aDiagram
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> recursiveTrace [
	<gtExample>
	| aBuilder aCaller aPartner aTrace aRoot anOuterCall anInnerCall aDeepestCall anImplicitReturn someSignals |
	aBuilder := self builder
			captureArguments: true;
			captureResults: true;
			yourself.
	aCaller := GtSequenceDiagramTraceFixture new.
	aPartner := GtSequenceDiagramTraceFixture new.
	aTrace := aBuilder recordDuring: [ aCaller startWith: aPartner ].
	self assert: aTrace completed.
	self assert: aTrace result equals: 2.
	self assert: aTrace activations size equals: 1.
	aRoot := aTrace activations first.
	anOuterCall := aRoot children first.
	anInnerCall := anOuterCall children first.
	aDeepestCall := anInnerCall children first.
	anImplicitReturn := aDeepestCall children first.
	self assert: aRoot receiver == aCaller.
	self assert: anOuterCall receiver == aPartner.
	self assert: anInnerCall receiver == aPartner.
	self assert: anOuterCall parent == aRoot.
	self assert: anOuterCall callerContext method == aRoot method.
	self
		assert: anOuterCall callerContext sourceNodeExecuted selector
		equals: #countdown:.
	self assert: anInnerCall parent == anOuterCall.
	self assert: anInnerCall id ~= anOuterCall id.
	self assert: anOuterCall arguments asArray equals: {2}.
	self assert: anInnerCall arguments asArray equals: {1}.
	self assert: anImplicitReturn method selector equals: #identity.
	self assert: anImplicitReturn outcome equals: #returned.
	self assert: anImplicitReturn result == aPartner.
	someSignals := aTrace signals.
	self
		assert: (someSignals collect: #key) asArray
		equals: #(enter enter enter enter enter return return return return return).
	self
		assert: (someSignals collect: #value) asArray
		equals: {aRoot.
				anOuterCall.
				anInnerCall.
				aDeepestCall.
				anImplicitReturn.
				anImplicitReturn.
				aDeepestCall.
				anInnerCall.
				anOuterCall.
				aRoot}.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> relayBadgeElement [
	<gtExample>
	| aTrace anAnswer anElement someLabels aLabel aBadge originalBounds spawnedObjects |
	aTrace := self relayThroughThirdObject.
	anAnswer := aTrace roots first children first.
	anElement := aTrace diagram asElement.
	anElement updateElementWithSpecification: anElement computeElementChildren.
	anElement forceLayout.

	someLabels := anElement
			allChildrenBreadthFirstSelect: [ :each | each isKindOf: GtSequenceDiagramMessageLabelElement ].
	self assert: someLabels size equals: 2.
	aLabel := someLabels detect: [ :each | each text asString = 'answer' ].
	self assert: aLabel children size equals: 2.
	aBadge := aLabel children first.
	self assert: (aBadge icon asElement geometry isKindOf: BlSvgPath).
	self
		assert: aBadge bounds inSpace asRectangle right
				< aLabel children last bounds inSpace asRectangle left.

	originalBounds := aLabel bounds inSpace asRectangle.
	aLabel parent styleHovered.
	anElement forceLayout.
	self assert: aLabel bounds inSpace asRectangle equals: originalBounds.
	aLabel parent styleDefault.

	spawnedObjects := OrderedCollection new.
	anElement
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | spawnedObjects add: anEvent object ].
	aBadge fireEvent: BlClickEvent new.
	aLabel children last fireEvent: BlClickEvent new.
	self
		assert: spawnedObjects asArray
		equals: {anAnswer callerContext.
				anAnswer}.
	^ anElement asPannableElement
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> relayExplanationLinks [
	<gtExample>
	<return: #BlPannableElement>
	| aScripter aScene aBadge |
	aScripter := BlScripter new element: self relayExplanationScene.
	aScene := aScripter element contentElement.
	aBadge := (aScene query // #sequenceDiagramIntermediaryBadge) anyOne.
	{#answer -> aBadge parent children last.
		#relay -> aBadge}
		do: [ :aLink | 
			| someSources aSource someLines aLine |
			someSources := OrderedCollection new.
			aScene explainer
				allExplanationChildrenWithModel: aLink key
				do: [ :anElement | someSources add: anElement ].
			self assert: someSources size equals: 1.
			aSource := someSources first.
			aSource dispatchEvent: (BlElementHoveredEvent new element: aSource).
			someLines := aScene children select: [ :each | each isKindOf: BlLineElement ].
			self assert: someLines size equals: 1.
			aLine := someLines first.
			self assert: aLine fromAnchor referenceElement == aSource.
			self assert: aLine toAnchor referenceElement == aLink value.
			aSource dispatchEvent: (BlElementUnhoveredEvent new element: aSource).
			self assert: aLine parent isNil ].
	^ aScripter elementWithoutParent
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> relayExplanationScene [
	<gtExample>
	<return: #BlPannableElement>
	| aTrace aDiagram anEditor aScene |
	aTrace := self relayThroughThirdObject.
	aDiagram := GtSequenceDiagramElement new.
	aDiagram
		withAsyncFutureDo: [ :aFuture | 
			aFuture
				whenSuccess: [ :anElement :aSpecification | 
					| aBadge |
					anElement updateElementWithSpecification: aSpecification.
					aBadge := (anElement query // #sequenceDiagramIntermediaryBadge) anyOne.
					aBadge
						addAptitude: (GtExplainerTargetAptitude new explanationModel: #relay).
					aBadge parent children last
						addAptitude: (GtExplainerTargetAptitude new explanationModel: #answer) ] ].
	aDiagram
		sequenceDiagramViewModel: (GtSequenceDiagramViewModel new sequenceDiagram: aTrace diagram).
	anEditor := BrEditor new
			aptitude: BrGlamorousRegularEditorAptitude;
			beReadOnlyWithoutSelection;
			hExact: 660;
			vFitContent;
			text: 'The ' asRopedText , ('answer' asRopedText glamorousExplanationFor: #answer)
					, (' message is drawn between the two recorded objects.' , String cr , 'The ')
							asRopedText , ('ellipsis' asRopedText glamorousExplanationFor: #relay)
					, ' button opens the call context of the skipped relay.' asRopedText.
	aScene := BrVerticalPane new
			fitContent;
			padding: (BlInsets all: 16);
			cellSpacing: 20;
			addChildren: {anEditor.
					aDiagram};
			yourself.
	aScene explainer isExplanationHolder: true.
	^ aScene asPannableElement
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> relayThroughThirdObject [
	<gtExample>
	| aCaller aCallee aRelay aTrace aCall anAnswer |
	aCaller := GtSequenceDiagramTraceFixture new.
	aCallee := GtSequenceDiagramTraceFixture new.
	aRelay := GtSequenceDiagramTraceRelayFixture new.
	aTrace := self builder
			recordDuring: [ aCaller requestAnswerFrom: aCallee through: aRelay ].

	self assert: aTrace result equals: 40.
	self assert: aTrace roots size equals: 1.
	aCall := aTrace roots first.
	self assert: aCall receiver == aCaller.
	self assert: aCall children size equals: 1.
	anAnswer := aCall children first.
	self assert: anAnswer method selector equals: #answer.
	self assert: anAnswer receiver == aCallee.
	self assert: anAnswer result equals: 40.
	self assert: anAnswer callerContext receiver == aRelay.
	self
		assert: anAnswer callerContext method
				== (GtSequenceDiagramTraceRelayFixture >> #answerFrom:).
	self assert: anAnswer callerContext sourceNodeExecuted selector equals: #answer.
	self
		assert: (aTrace diagram participants allButFirst collect: #model) asArray
		equals: {aCaller.
				aCallee}.
	self
		assert: aTrace diagram messages first messages first intermediary
				== anAnswer callerContext.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> runtimeClassSelectionTrace [
	<gtExample>
	| fixtureClass aFixture aPartner aBuilder aTrace aBridge aClassCall |
	fixtureClass := GtSequenceDiagramTraceFixture.
	aFixture := fixtureClass new.
	aPartner := fixtureClass new.
	aBuilder := self builder.
	aTrace := aBuilder
			recordDuring: [ self
					assert: (fixtureClass methods , fixtureClass classSide methods
							allSatisfy: [ :each | GtSequenceDiagramTraceProbe isInstalledOn: each ]).
				aFixture throughUnannotatedSend: aPartner.
				aFixture manualAnswer.
				fixtureClass classAnswer ].
	self assert: aTrace result equals: 41.
	self
		assert: (aTrace roots collect: [ :each | each method selector ])
		equals: #(throughUnannotatedSend: manualAnswer classAnswer).
	aBridge := aTrace roots first children first.
	self assert: aBridge method selector equals: #sendAnswerTo:.
	self assert: aBridge children first method selector equals: #answer.
	self assert: aBridge children first receiver == aPartner.
	aClassCall := aTrace roots last.
	self assert: aClassCall receiver == fixtureClass.
	self assert: aClassCall method methodClass == fixtureClass classSide.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> runtimeMethodSelectionTrace [
	<gtExample>
	| fixtureClass aFixture aMethod aBuilder aTrace anActivation |
	fixtureClass := GtSequenceDiagramTraceFixture.
	aFixture := fixtureClass new.
	aMethod := fixtureClass >> #manualAnswer.
	aBuilder := GtSequenceDiagramTraceBuilder new
			methods: {aMethod};
			yourself.
	aTrace := aBuilder
			recordDuring: [ aFixture answer.
				aFixture manualAnswer ].
	anActivation := aTrace activations first.
	self assert: anActivation method == aMethod.
	self assert: anActivation receiver == aFixture.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> runtimeMixedSelectionTrace [
	<gtExample>
	| fixtureClass aFixture aClassMethod anInstanceMethod aBuilder aTrace |
	fixtureClass := GtSequenceDiagramTraceFixture.
	aFixture := fixtureClass new.
	aClassMethod := fixtureClass class >> #classAnswer.
	anInstanceMethod := fixtureClass >> #manualAnswer.
	aBuilder := GtSequenceDiagramTraceBuilder new
			classes: {fixtureClass class};
			methods: {aClassMethod.
					anInstanceMethod};
			yourself.
	aTrace := aBuilder
			recordDuring: [ aFixture answer.
				fixtureClass classAnswer.
				aFixture manualAnswer ].
	self
		assert: (aTrace activations collect: [ :each | each method selector ])
		equals: #(classAnswer manualAnswer).
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> unannotatedBridgeTrace [
	<gtExample>
	| fixtureClass aCaller aPartner aBuilder aTrace aRoot anAnswer aCallerContext |
	fixtureClass := GtSequenceDiagramTraceFixture.
	aCaller := fixtureClass new.
	aPartner := fixtureClass new.
	aBuilder := GtSequenceDiagramTraceBuilder new
			methods: {fixtureClass >> #throughUnannotatedSend:.
					fixtureClass >> #answer};
			yourself.
	aTrace := aBuilder recordDuring: [ aCaller throughUnannotatedSend: aPartner ].
	aRoot := aTrace activations first.
	self assert: aRoot method selector equals: #throughUnannotatedSend:.
	self assert: aRoot children size equals: 1.
	anAnswer := aRoot children first.
	self assert: anAnswer method selector equals: #answer.
	self assert: anAnswer receiver == aPartner.
	self assert: anAnswer parent == aRoot.
	aCallerContext := anAnswer callerContext.
	self assert: aCallerContext method selector equals: #sendAnswerTo:.
	self assert: aCallerContext receiver == aCaller.
	self assert: aCallerContext sourceNodeExecuted selector equals: #answer.
	self assert: aCallerContext sender isNil.
	self
		assert: aRoot callerContext sourceNodeExecuted selector
		equals: #throughUnannotatedSend:.
	^ aTrace
]
