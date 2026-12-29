Class {
	#name : #GtLightThemeExamples,
	#superclass : #GtThemeExamples,
	#category : #'GToolkit-World-Examples'
}

{ #category : #examples }
GtLightThemeExamples >> acpInterfaceColors [
	<gtExample>
	<return: #BlScripter>
	^ self acpInterfaceColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> acpSessionBadgeColors [
	<gtExample>
	<return: #BlScripter>
	^ self acpSessionBadgeColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> acpWorkGraphColors [
	<gtExample>
	<return: #BlScripter>
	^ self acpWorkGraphColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> asyncWidgetRenderingForeground [
	<gtExample>
	<return: #BlScripter>
	^ self asyncWidgetRenderingForegroundWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> baselinePackageExpanderBackground [
	<gtExample>
	<return: #BlScripter>
	^ self baselinePackageExpanderBackgroundWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> baselinePackageOccurrenceHighlight [
	<gtExample>
	<return: #BlScripter>
	^ self baselinePackageOccurrenceHighlightWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - coder' }
GtLightThemeExamples >> behaviorDefinitionSlotBackground [
	<gtExample>
	<return: #BlScripter>
	^ self behaviorDefinitionSlotBackgroundWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> credentialInputBordersInLightTheme [
	<gtExample>
	<return: #BlScripter>
	^ self credentialInputBordersWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - debugger' }
GtLightThemeExamples >> debuggerBreakpointMenuColors [
	<gtExample>
	<return: #BlScripter>
	^ self debuggerBreakpointMenuColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - debugger' }
GtLightThemeExamples >> debuggerDetailsPaneColors [
	<gtExample>
	<return: #BlScripter>
	^ self debuggerDetailsPaneColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - debugger' }
GtLightThemeExamples >> debuggerExecutionButtonColors [
	<gtExample>
	<return: #BlScripter>
	^ self debuggerExecutionButtonColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #debugger }
GtLightThemeExamples >> debuggerObjectStateComparisonPaints [
	<gtExample>
	<return: #BlScripter>
	^ self debuggerObjectStateComparisonPaintsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - debugger' }
GtLightThemeExamples >> debuggerProgramCounterHighlight [
	<gtExample>
	<return: #BlScripter>
	^ self debuggerProgramCounterHighlightWithTheme: BrGlamorousLightTheme new
]

{ #category : #debugger }
GtLightThemeExamples >> debuggerRedirectInputPaints [
	<gtExample>
	<return: #BlScripter>
	^ self debuggerRedirectInputPaintsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - debugger' }
GtLightThemeExamples >> debuggerStackNavigation [
	<gtExample>
	<return: #BlScripter>
	^ self debuggerStackNavigationWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - debugger' }
GtLightThemeExamples >> debuggerVariableErrorColors [
	<gtExample>
	<return: #BlScripter>
	^ self debuggerVariableErrorColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #debugger }
GtLightThemeExamples >> debuggingStackSignalTextPaints [
	<gtExample>
	<return: #BrLabel>
	^ self debuggingStackSignalTextPaintsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> hoverOverLepiterTextAndPharoSnippets [
	<gtExample>
	<return: #BlScripter>
	| aWorldExamples aScripter aTheme aBackgroundColor aShadowColor |
	aWorldExamples := GtWorldByScripterExamples new.
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	aTheme := aScripter element theme.
	aBackgroundColor := aTheme default contentBackground
			blocResolveColorForTheme: aTheme.
	aShadowColor := aTheme default defaultShadowColor.
	aWorldExamples
		hoverOverLepiterSnippetsIn: aScripter
		afterEach: [ :aSnippetClass | 
			self
				assertLepiterSnippetBackground: aBackgroundColor
				shadowColor: aShadowColor
				of: aSnippetClass
				in: aScripter ].
	^ aScripter
]

{ #category : #examples }
GtLightThemeExamples >> jobNotificationSummaryColors [
	<gtExample>
	<return: #BlScripter>
	^ self
		jobNotificationSummaryColorsWithTheme: BrGlamorousLightTheme new
		switchingTo: BrGlamorousDarkTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterAnnotationCodeFonts [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterAnnotationCodeFontsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterBindingsButtonIconForeground [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	self assertLepiterBindingsButtonIconForegroundIn: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterCompositeToolSwitcherColors [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	self assertLepiterCompositeToolSwitcherColorsIn: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterCreateExampleCodeFont [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterCreateExampleCodeFontWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> lepiterEvaluatedMetaColors [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	self assertLepiterEvaluatedMetaColorsIn: aScripter.
	^ aScripter
]

{ #category : #examples }
GtLightThemeExamples >> lepiterEvaluatedRawIconColors [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	self assertLepiterEvaluatedRawIconsIn: aScripter.
	^ aScripter
]

{ #category : #examples }
GtLightThemeExamples >> lepiterExampleRenderingForeground [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterExampleRenderingForegroundWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterExportColors [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterExportColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> lepiterInspectorSnippetsTableColors [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	self assertLepiterInspectorSnippetsTableColorsIn: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterLinkHoverColors [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterLinkHoverColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> lepiterPageBindingsTableColors [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	self assertLepiterBindingsTableColorsIn: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterPageLinkColors [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterPageLinkColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterPageTitleBackground [
	<gtExample>
	<return: #BlScripter>
	| aScripter aTheme |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	aTheme := aScripter element theme.
	self
		assertLepiterPageTitleBackground: (aTheme default contentBackground blocResolveColorForTheme: aTheme)
		in: aScripter.
	self assertLepiterPageTitleFontUpdatesIn: aScripter.
	self assertLepiterPageTitleAddButtonColorsIn: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterPageWithExpandedActionsMenu [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	GtWorldByScripterExamples new openLepiterPageActionsMenuIn: aScripter.
	self assertLepiterPageActionsMenuColorsIn: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterPageWithTextAndPharoSnippets [
	<gtExample>
	<return: #BlScripter>
	| aWorldExamples aScripter aTheme |
	aWorldExamples := GtWorldByScripterExamples new.
	aScripter := aWorldExamples addLepiterPageWithTextAndPharoSnippets.
	aTheme := BrGlamorousLightTheme new.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the light theme';
				block: [ :anElement | 
					anElement
						theme: aTheme;
						background: aTheme default appBackground ] ].
	self
		assertLepiterPageBackground: Color white
		snippetForeground: Color black
		in: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterPaneToolbarButtonColors [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	GtWorldByScripterExamples new hoverOverLepiterPaneIn: aScripter.
	self assertTreePagerPaneButtonColorsIn: aScripter.
	^ aScripter
]

{ #category : #examples }
GtLightThemeExamples >> lepiterPharoSnippetExpanderColors [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	self assertLepiterPharoSnippetExpanderColorsIn: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterRegisterDatabaseTextFont [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterRegisterDatabaseTextFontWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterSearchAndToolsLinkStatuses [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterSearchAndToolsLinkStatusesWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterSearchAndToolsPageComparison [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterSearchAndToolsPageComparisonWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterSearchAndToolsResults [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterSearchAndToolsResultsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterSnippetAndPageExampleColors [
	<gtExample>
	<return: #BlScripter>
	^ GtThemeExamples new
		lepiterSnippetAndPageExampleColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterSnippetAndPageHoverColors [
	<gtExample>
	<return: #BlScripter>
	^ GtThemeExamples new
		lepiterSnippetAndPageHoverColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterSnippetDecorationButtonBackgrounds [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	self assertLepiterSnippetDecorationBackgroundsIn: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterSnippetToolsColors [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterSnippetToolsColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterTextSnippetColors [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterTextSnippetColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #'examples - lepiter' }
GtLightThemeExamples >> lepiterTextSnippetFonts [
	<gtExample>
	<return: #BlScripter>
	^ self lepiterTextSnippetFontsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> lepiterTreePagerConfigurationColors [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	self assertLepiterTreePagerConfigurationColorsIn: aScripter.
	^ aScripter
]

{ #category : #magritte }
GtLightThemeExamples >> magritteActionColors [
	<gtExample>
	<return: #BlScripter>
	^ self magritteActionColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #magritte }
GtLightThemeExamples >> magritteReadOnlyEditorColors [
	<gtExample>
	<return: #BlScripter>
	^ self magritteReadOnlyEditorColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #magritte }
GtLightThemeExamples >> magritteValidationColors [
	<gtExample>
	<return: #BlScripter>
	^ self magritteValidationColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> messageCodeFonts [
	<gtExample>
	<return: #BlScripter>
	^ self messageCodeFontsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> messageExampleErrorLinkColors [
	<gtExample>
	<return: #BlScripter>
	^ self messageExampleErrorLinkColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> messageLinkColors [
	<gtExample>
	<return: #BlScripter>
	^ self messageLinkColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> messageMarkupUnderlays [
	<gtExample>
	<return: #BlText>
	^ self messageMarkupUnderlaysWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> messageSymbolButtonCodeFont [
	<gtExample>
	<return: #BlScripter>
	^ self messageSymbolButtonCodeFontWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderClassExpanderBackground [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderClassExpanderBackgroundWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderCompletionColors [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderCompletionColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderDefineClassPreviewBackground [
	<gtExample>
	<return: #BlScripter>
	^ self
		methodCoderDefineClassPreviewBackgroundWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderDeprecationColors [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderDeprecationColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderDynamicHighlightColors [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderDynamicHighlightColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderEvaluationMarkerColors [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderEvaluationMarkerColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderExampleStatusColors [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderExampleStatusColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderFoldableTextHighlight [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderFoldableTextHighlightWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderParenthesesHighlight [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderParenthesesHighlightWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderPrintResultColors [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderPrintResultColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderPrintResultMenuButtonColors [
	<gtExample>
	<return: #BlScripter>
	^ self
		methodCoderPrintResultMenuButtonColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderPrintResultTooltipColors [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderPrintResultTooltipColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderSyntaxErrorColors [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderSyntaxErrorColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> methodCoderTimeLimitColors [
	<gtExample>
	<return: #BlScripter>
	^ self methodCoderTimeLimitColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> newWorldUsesDefaultTheme [
	<gtExample>
	<return: #GtWorld>
	^ self
		newWorldUsesDefaultTheme: BrGlamorousLightTheme new
		after: BrGlamorousDarkTheme new
]

{ #category : #examples }
GtLightThemeExamples >> notificationBadgeAndCardColors [
	<gtExample>
	<return: #BlScripter>
	^ self
		notificationBadgeAndCardColorsWithTheme: BrGlamorousLightTheme new
		switchingTo: BrGlamorousDarkTheme new
]

{ #category : #examples }
GtLightThemeExamples >> notificationListColors [
	<gtExample>
	<return: #BlScripter>
	^ self
		notificationListColorsWithTheme: BrGlamorousLightTheme new
		switchingTo: BrGlamorousDarkTheme new
]

{ #category : #'examples - coder' }
GtLightThemeExamples >> packageCoderTitleFonts [
	<gtExample>
	<return: #BlScripter>
	^ self packageCoderTitleFontsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> phlowForwarderRenderingForeground [
	<gtExample>
	<return: #BlScripter>
	^ self phlowForwarderRenderingForegroundWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> scripterSourceReferenceColors [
	<gtExample>
	<return: #BlScripter>
	^ self scripterSourceReferenceColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> spotterBrokenSearchColors [
	<gtExample>
	<return: #BlScripter>
	^ self spotterBrokenSearchColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> spotterIconPreviewColors [
	<gtExample>
	<return: #BlScripter>
	^ self spotterIconPreviewColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> spotterLegacyDropdownBackground [
	<gtExample>
	<return: #BlScripter>
	^ self spotterLegacyDropdownBackgroundWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> spotterRenderingForeground [
	<gtExample>
	<return: #BlScripter>
	^ self spotterRenderingForegroundWithTheme: BrGlamorousLightTheme new
]

{ #category : #debugger }
GtLightThemeExamples >> stackDebuggerPanePaints [
	<gtExample>
	<return: #BlScripter>
	^ self stackDebuggerPanePaintsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> worldCardColors [
	<gtExample>
	<return: #BlScripter>
	^ self worldCardColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> worldCoderColors [
	<gtExample>
	<return: #BlScripter>
	^ self worldCoderWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> worldMenuIconColors [
	<gtExample>
	<return: #BlScripter>
	^ self
		worldMenuIconColorsWithTheme: BrGlamorousLightTheme new
		switchingTo: BrGlamorousDarkTheme new
]

{ #category : #examples }
GtLightThemeExamples >> worldSectionCardColors [
	<gtExample>
	<return: #BlScripter>
	^ self worldSectionCardColorsWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> worldSpotterColors [
	<gtExample>
	<return: #BlScripter>
	^ self worldSpotterWithTheme: BrGlamorousLightTheme new
]

{ #category : #examples }
GtLightThemeExamples >> worldTabColors [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self lepiterPageWithTextAndPharoSnippets.
	self assertWorldTabColorsIn: aScripter.
	^ aScripter
]
