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
	| recorderClasses fixtureClass aRecorder aBuilder aFixture links aTrace aCapture aScriptSetup aProjection |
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
	links := OrderedCollection new.
	aTrace := [ {aRecorder -> recorderClasses.
			aBuilder -> {fixtureClass}}
			do: [ :selection | 
				(selection value flatCollect: [ :each | each methods , each classSide methods ])
					do: [ :method | 
						| link |
						link := GtSequenceDiagramTraceProbe
								linkForMethod: method
								builder: selection key.
						links add: link.
						method ast link: link ] ].
		aRecorder
			recordDuring: [ | workloadTrace |
				workloadTrace := aBuilder
						recordDuring: [ aFixture answer.
							fixtureClass classAnswer ].
				workloadTrace diagram.
				workloadTrace ] ] ensure: [ links reverseDo: #uninstall ].
	self assert: (links noneSatisfy: #hasNodes).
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
	| aFixture aTrace anActivation contextRows resultRow |
	aFixture := GtSequenceDiagramTraceFixture new.
	aTrace := self
			withProbesOn: {aFixture class >> #evaluate:}
			builder: self builder
			do: [ :aBuilder | 
				| aNilTrace anUncapturedTrace |
				aNilTrace := aBuilder recordDuring: [ aFixture evaluate: [ nil ] ].
				aBuilder captureResults: false.
				anUncapturedTrace := aBuilder recordDuring: [ aFixture evaluate: [ 42 ] ].
				self assert: anUncapturedTrace result equals: 42.
				self assert: anUncapturedTrace roots first hasCapturedResult not.
				aNilTrace ].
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
	aTrace := self
			withProbesOn: {GtSequenceDiagramTraceFixture >> #recoverWith:.
					GtSequenceDiagramTraceFixture >> #fails.
					GtSequenceDiagramTraceFixture >> #answer}
			builder: self builder
			do: [ :aBuilder | aBuilder recordDuring: [ aCaller recoverWith: aPartner ] ].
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
	aTrace := self
			withProbesOn: {GtSequenceDiagramTraceFixture class >> #classAnswer}
			builder: self builder
			do: [ :aBuilder | aBuilder recordDuring: [ GtSequenceDiagramTraceFixture classAnswer ] ].
	self assert: aTrace activations size equals: 1.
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
	| aMethod aLink aFixture aTrace existingLinkRan aBuilder rejectedProbe |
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
	[ GtSequenceDiagramTraceProbe
		linkForMethod: GtSequenceDiagramTraceFixture >> #answer
		builder: aBuilder ] on: Error do: [ :failure | rejectedProbe := failure ].
	self assert: rejectedProbe notNil.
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
	aTrace := self
			withProbesOn: {GtSequenceDiagramTraceFixture >> #countdown:.
					GtSequenceDiagramTraceFixture >> #identity}
			builder: self builder
			do: [ :aBuilder | aBuilder recordDuring: [ GtSequenceDiagramTraceFixture new countdown: 0 ] ].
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
	| aBuilder aFixture aFailure aTrace aNextTrace anUnwoundCall someSignals |
	aBuilder := self builder.
	aFixture := GtSequenceDiagramTraceFixture new.
	self
		withProbesOn: {GtSequenceDiagramTraceFixture >> #fails.
				GtSequenceDiagramTraceFixture >> #answer}
		builder: aBuilder
		do: [ [ aBuilder recordDuring: [ aFixture fails ] ]
				on: Error
				do: [ :anError | aFailure := anError ].
			self assert: aFailure isNotNil.
			self assert: aFailure messageText equals: 'Trace fixture failure'.
			aTrace := aBuilder lastTrace.
			self assert: aTrace completed not.
			anUnwoundCall := aTrace activations first.
			self assert: anUnwoundCall outcome equals: #unwound.
			self assert: anUnwoundCall hasCapturedResult not.
			self
				assert: (GtSequenceDiagramTraceProbe
						isInstalledOn: GtSequenceDiagramTraceFixture >> #fails).
			aNextTrace := aBuilder recordDuring: [ aFixture answer ] ].
	self
		assert: (GtSequenceDiagramTraceProbe
				isInstalledOn: GtSequenceDiagramTraceFixture >> #fails) not.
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
	| aFixture aScript aTrace aDiagram anActor anActorElement anOpenedObject |
	aFixture := GtSequenceDiagramTraceFixture new.
	aScript := [ aFixture answer ].
	aTrace := self
			withProbesOn: {GtSequenceDiagramTraceFixture >> #answer}
			builder: self builder
			do: [ :aBuilder | aBuilder recordDuring: aScript ].
	aDiagram := aTrace diagram.
	anActor := aDiagram participants first.
	self assert: anActor name equals: 'Execution'.
	self assert: anActor model == aScript.
	anActorElement := aDiagram asElement computeElementChildren
			participantHeaderElements first.
	anActorElement
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | anOpenedObject := anEvent object ].
	anActorElement dispatchEvent: BlClickEvent new.
	self assert: anOpenedObject == aScript.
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
	| aFixture aMethod aBuilder aLink anOpenTrace aTrace |
	aFixture := GtSequenceDiagramTraceFixture new.
	aMethod := aFixture class >> #evaluate:.
	aBuilder := GtSequenceDiagramTraceBuilder new
			methods: {aMethod};
			yourself.
	aLink := GtSequenceDiagramTraceProbe linkForMethod: aMethod builder: aBuilder.
	[ aMethod ast link: aLink.
	aTrace := aBuilder
			recordDuring: [ aFixture
					evaluate: [ anOpenTrace := GtSequenceDiagramTraceScope value value.
						self assert: anOpenTrace roots first outcome equals: #entered.
						aFixture evaluate: [ 42 ].
						self
							assert: anOpenTrace roots first children first outcome
							equals: #returned ] ] ] ensure: [ aLink uninstall ].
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
	aTrace := self
			withProbesOn: {GtSequenceDiagramTraceFixture >> #escapeThrough:.
					GtSequenceDiagramTraceFixture >> #evaluate:}
			builder: self builder
			do: [ :aBuilder | aBuilder recordDuring: [ aCaller escapeThrough: aPartner ] ].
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
GtSequenceDiagramTraceBuilderExamples >> preinstalledProbeTrace [
	<gtExample>
	| aBuilder anotherBuilder aFixture aMethod aLink aTrace anotherTrace aRepeatedTrace aFilteredTrace |
	aFixture := GtSequenceDiagramTraceFixture new.
	aMethod := GtSequenceDiagramTraceFixture >> #manualAnswer.
	aBuilder := GtSequenceDiagramTraceBuilder new
			methods: {aMethod};
			yourself.
	anotherBuilder := GtSequenceDiagramTraceBuilder new
			methods: {aMethod};
			yourself.
	aLink := GtSequenceDiagramTraceProbe linkForMethod: aMethod builder: aBuilder.
	[ aMethod ast link: aLink.
	aTrace := aBuilder
			recordDuring: [ aFixture manualAnswer.
				aFixture answer ].
	self assert: aTrace completed.
	self assert: aTrace result equals: 40.
	self assert: aTrace activations size equals: 1.
	self assert: aTrace activations first method selector equals: #manualAnswer.
	anotherTrace := anotherBuilder recordDuring: [ aFixture manualAnswer ].
	self assert: anotherTrace activations isEmpty.
	self assert: anotherTrace result equals: 42.
	aRepeatedTrace := aBuilder recordDuring: [ aFixture manualAnswer ].
	self assert: aRepeatedTrace activations size equals: 1.
	self
		assert: aRepeatedTrace activations first method selector
		equals: #manualAnswer.
	self assert: aRepeatedTrace result equals: 42.
	self assert: aLink hasNodes.
	aBuilder methods: {GtSequenceDiagramTraceFixture >> #answer}.
	aFilteredTrace := aBuilder recordDuring: [ aFixture manualAnswer ].
	self assert: aFilteredTrace activations isEmpty.
	self assert: aFilteredTrace result equals: 42 ] ensure: [ aLink uninstall ].
	self assert: aLink hasNodes not.
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> processScopedTrace [
	<gtExample>
	| aTrace aFixture aPartner aDone aPartnerResult anActivation someSignals |
	aFixture := GtSequenceDiagramTraceFixture new.
	aPartner := GtSequenceDiagramTraceFixture new.
	aDone := Semaphore new.
	aTrace := self
			withProbesOn: {GtSequenceDiagramTraceFixture >> #answer}
			builder: self builder
			do: [ :aBuilder | 
				aBuilder
					recordDuring: [ [ [ aPartnerResult := aPartner answer ] ensure: [ aDone signal ] ] fork.
						aDone wait.
						aFixture answer ] ].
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
	aTrace := self
			withProbesOn: someFixtureMethods
					, {builderClass >> #enterMethod:receiver:arguments:callerContext:in:.
							builderClass >> #returnFrom:result:in:.
							builderClass >> #unwindFrom:in:}
			builder: aBuilder
			do: [ aBuilder
					recordDuring: [ [ aFixture fails ]
							on: Error
							do: [ :failure | self assert: failure messageText equals: 'Trace fixture failure' ].
						aFixture answer ] ].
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
	aTrace := self
			withProbesOn: {GtSequenceDiagramTraceFixture >> #startWith:.
					GtSequenceDiagramTraceFixture >> #countdown:.
					GtSequenceDiagramTraceFixture >> #identity}
			builder: aBuilder
			do: [ aBuilder recordDuring: [ aCaller startWith: aPartner ] ].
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
GtSequenceDiagramTraceBuilderExamples >> runtimeClassSelectionTrace [
	<gtExample>
	| fixtureClass aFixture aPartner aBuilder aTrace aBridge aClassCall |
	fixtureClass := GtSequenceDiagramTraceFixture.
	aFixture := fixtureClass new.
	aPartner := fixtureClass new.
	aBuilder := self builder.
	aTrace := self
			withProbesOnClasses: {fixtureClass}
			builder: aBuilder
			do: [ self
					assert: (fixtureClass methods , fixtureClass classSide methods
							allSatisfy: [ :each | GtSequenceDiagramTraceProbe isInstalledOn: each ]).
				aBuilder
					recordDuring: [ aFixture throughUnannotatedSend: aPartner.
						aFixture manualAnswer.
						fixtureClass classAnswer ] ].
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
	aTrace := self
			withProbesOn: {fixtureClass >> #answer.
					aMethod}
			builder: aBuilder
			do: [ aBuilder
					recordDuring: [ aFixture answer.
						aFixture manualAnswer ] ].
	self assert: aTrace result equals: 42.
	self assert: aTrace activations size equals: 1.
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
	aTrace := self
			withProbesOn: {fixtureClass >> #answer.
					aClassMethod.
					anInstanceMethod}
			builder: aBuilder
			do: [ aBuilder
					recordDuring: [ aFixture answer.
						fixtureClass classAnswer.
						aFixture manualAnswer ] ].
	self
		assert: (aTrace activations collect: [ :each | each method selector ])
		equals: #(classAnswer manualAnswer).
	^ aTrace
]

{ #category : #examples }
GtSequenceDiagramTraceBuilderExamples >> unannotatedBridgeTrace [
	<gtExample>
	| fixtureClass aCaller aPartner aTrace aRoot anAnswer aCallerContext |
	fixtureClass := GtSequenceDiagramTraceFixture.
	aCaller := fixtureClass new.
	aPartner := fixtureClass new.
	aTrace := self
			withProbesOn: {fixtureClass >> #throughUnannotatedSend:.
					fixtureClass >> #answer}
			builder: self builder
			do: [ :aBuilder | aBuilder recordDuring: [ aCaller throughUnannotatedSend: aPartner ] ].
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

{ #category : #support }
GtSequenceDiagramTraceBuilderExamples >> withProbesOn: someMethods builder: aBuilder do: aBlock [
	| links |
	links := OrderedCollection new.
	^ [ someMethods
		do: [ :method | 
			| link |
			link := GtSequenceDiagramTraceProbe linkForMethod: method builder: aBuilder.
			links add: link.
			method ast link: link ].
	aBlock cull: aBuilder ] ensure: [ links reverseDo: #uninstall ]
]

{ #category : #private }
GtSequenceDiagramTraceBuilderExamples >> withProbesOnClasses: someClasses builder: aBuilder do: aBlock [
	| behaviors |
	behaviors := IdentitySet new.
	someClasses
		do: [ :each | 
			behaviors add: each.
			each isMeta ifFalse: [ behaviors add: each classSide ] ].
	^ self
		withProbesOn: (behaviors flatCollect: #methods)
		builder: aBuilder
		do: aBlock
]
