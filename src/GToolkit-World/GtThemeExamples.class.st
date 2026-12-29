"
I provide shared theme assertions for World scenarios.
"
Class {
	#name : #GtThemeExamples,
	#superclass : #Object,
	#category : #'GToolkit-World-Examples'
}

{ #category : #examples }
GtThemeExamples >> acpInterfaceColorsWithTheme: aTheme [
	| aSession anAssistant aConfiguration aReport aReportElement aPane aScripter aMetadataColor |
	aSession := GtLACPExamples new session.
	aSession prompt: 'Show a working conversation'.
	anAssistant := aSession currentTurn assistantMessage asElement.
	aConfiguration := GtLACPSessionConfigurationElement new
			configOptions: GtLACPSessionConfigurationExamples new codexOptions;
			yourself.
	aReport := GtLACPToolCallExamples new bashCodeAndOutput.
	aReportElement := (aReport gtCodeAndOutputFor: GtPhlowView empty) asElement.
	aPane := BrVerticalPane new
			matchParent;
			theme: aTheme;
			background: aTheme default contentBackground;
			addChild: anAssistant;
			addChild: aConfiguration;
			addChild: aReportElement as: #bashReport;
			yourself.
	aScripter := BlScripter new
			extent: 760 @ 620;
			element: aPane.
	aScripter
		mouseMoveOverStep: [ :aStep | 
			aStep
				label: 'Hover over the ACP assistant message';
				// GtLACPAssistantMessageElement ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the ACP message hover shadow';
				// GtLACPAssistantMessageElement;
				value: [ :aMessage | 
						| aShadow |
						aShadow := aMessage effect.
						{aShadow class.
							aShadow color class.
							aShadow color blocResolveColorForTheme: aMessage theme} ]
					equals: {BrGlamorousShadowEffect.
							BlThemeableColor.
							aTheme default defaultShadowColor blocResolveColorForTheme: aTheme} ].
	aMetadataColor := aTheme label metadataTextForeground
			blocResolveColorForTheme: aTheme.
	#(#'acp-work-indicator' #'acp-timestamp')
		do: [ :anId | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check ACP message metadata';
						id: anId;
						// BlTextElement;
						value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
							equals: aMetadataColor ] ].
	self
		assertLabels: #('Model:' 'Reasoning effort:')
		foreground: aMetadataColor
		in: aScripter.
	aScripter doStep: [ :aStep | aStep block: [ aConfiguration expand ] ].
	self
		assertLabels: #('Reasoning Effort:' 'Approval Preset:')
		foreground: aMetadataColor
		in: aScripter.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the shell report surfaces';
				value: [ :aRoot | 
						| aShell |
						aShell := aRoot childNamed: #bashReport.
						{aShell} , aShell children asArray
							collect: [ :anElement | anElement background paint color blocResolveColorForTheme: anElement theme ] ]
					equals: {aTheme default backdropBackground rawColor.
							aTheme default contentBackground rawColor.
							aTheme default contentBackground rawColor} ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> acpSessionBadgeColorsWithTheme: aTheme [
	| cases aContext aRequest aPane aScripter anAttentionAccent |
	cases := {{#ready.
				GtLACPExamples new session.
				aTheme status successBackgroundColor.
				false}.
			{#prompting.
				GtLACPExamples new session
					prompt: 'Show the running session';
					yourself.
				aTheme status activityBackgroundColor.
				false}.
			{#failed.
				GtLACPExamples new session
					state: GtLACPSessionFailedState new;
					yourself.
				aTheme status errorBackgroundColor.
				false}.
			{#disconnected.
				GtLACPExamples new session
					state: GtLACPSessionDisconnectedState new;
					yourself.
				aTheme status failureBackgroundColor.
				true}}.
	aContext := GtLACPAttentionExamples new questionContext.
	aRequest := aContext at: 'request'.
	anAttentionAccent := aTheme status notificationBadgeBackground rawColor.
	cases := cases
			, {{#inputNeeded.
						aContext at: 'session'.
						aTheme status notificationBadgeBackground.
						false}}.
	aPane := BrVerticalPane new
			matchParent;
			theme: aTheme;
			background: aTheme default contentBackground;
			cellSpacing: 8;
			yourself.
	cases
		do: [ :aCase | 
			aPane
				addChild: (GtLACPSessionStateElement new
						session: aCase second;
						yourself)
				as: aCase first ].
	aPane
		addChild: (GtLACPInputNeededElement new
				forRequest: aRequest;
				yourself)
		as: #attention.
	aPane addChild: aRequest inputNotification asElement as: #notification.
	aScripter := BlScripter new
			extent: 440 @ 260;
			element: aPane.
	cases
		do: [ :aCase | 
			| anAccent aBackground aForeground |
			anAccent := aCase third blocResolveColorForTheme: aTheme.
			aBackground := aCase fourth
					ifTrue: [ Color transparent ]
					ifFalse: [ anAccent ].
			aForeground := aTheme label defaultTextForeground
					blocResolveColorForTheme: aTheme.
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the ACP ' , aCase first asString , ' badge';
						value: [ :aRoot | 
								| aMarker aGlyph |
								aMarker := (aRoot childNamed: aCase first)
										childNamed: #'acp-session-state-marker'.
								aGlyph := (aMarker query // BlTextElement) anyOne.
								{aMarker background isTransparent
										ifTrue: [ Color transparent ]
										ifFalse: [ aMarker background paint color blocResolveColorForTheme: aMarker theme ].
									aMarker border paint color blocResolveColorForTheme: aMarker theme.
									self resolvedTextForegroundOf: aGlyph} ]
							equals: {aBackground.
									anAccent.
									aForeground} ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the ACP attention badge';
				value: [ :aRoot | 
						| aMarker aGlyph |
						aMarker := (aRoot childNamed: #attention) children first.
						aGlyph := (aMarker query // BlTextElement) anyOne.
						{aMarker background paint color blocResolveColorForTheme: aMarker theme.
							aMarker border paint color blocResolveColorForTheme: aMarker theme.
							self resolvedTextForegroundOf: aGlyph} ]
					equals: {anAttentionAccent.
							anAttentionAccent.
							anAttentionAccent contrastingBlackAndWhiteColor} ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the ACP attention notification';
				value: [ :aRoot | 
						| aBorder |
						aBorder := (aRoot childNamed: #notification) borderElement borderElement.
						{aBorder background paint color blocResolveColorForTheme: aBorder theme.
							aBorder border paint color blocResolveColorForTheme: aBorder theme} ]
					equals: {anAttentionAccent alpha: 0.15.
							anAttentionAccent} ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> acpWorkGraphColorsWithTheme: aTheme [
	| graph graphElement scripter palette aForm |
	graph := GtLACPWorkGraphExamples new nestedLanesAndReturns.
	graphElement := graph asElement.
	graphElement
		theme: aTheme;
		background: aTheme default contentBackground.
	scripter := BlScripter new
			extent: 1300 @ 700;
			model: graph;
			element: graphElement;
			yourself.
	scripter pulseUntilReady.
	palette := aTheme default distinctTenStrongColors.
	aForm := scripter root exportAsForm.
	scripter
		checkStep: [ :step | 
			step
				label: 'Draw the caller and agent lanes with the theme colors';
				id: #'acp-work-graph-row-2';
				value: [ :rowElement | 
						{rowElement row graph callerLane.
							rowElement row lane}
							with: {aTheme status neutralBorderColor.
									palette first}
							collect: [ :lane :paint | 
								| aPixel aColor |
								aPixel := (rowElement localPointToGlobal: lane x @ 8) rounded.
								aColor := paint blocResolveColorForTheme: aTheme.
								((aForm colorAt: aPixel) diff: aColor) <= (2.0 / 255.0) ] ]
					equals: #(true true) ].
	scripter
		checkStep: [ :step | 
			step
				label: 'Use the agent lane color for its connection';
				id: #'acp-work-graph-row-1';
				// #'acp-work-graph-connection';
				value: [ :connection | connection border paint color blocResolveColorForTheme: connection theme ]
					equals: (palette first blocResolveColorForTheme: aTheme) ].
	scripter
		checkStep: [ :step | 
			step
				label: 'Use the agent lane color for the tool marker';
				id: #'acp-work-graph-row-4';
				// #'acp-work-graph-marker';
				value: [ :marker | 
						{marker background paint color blocResolveColorForTheme: marker theme.
							marker border paint color blocResolveColorForTheme: marker theme} ]
					equals: ({palette second.
							palette second}
							collect: [ :paint | paint blocResolveColorForTheme: aTheme ]) ].
	^ scripter
]

{ #category : #asserting }
GtThemeExamples >> assertBadgeColorsOf: aLabel in: aContainer [
	| aTheme aGlyph aForeground |
	aTheme := aLabel theme.
	aGlyph := (aLabel query // BlTextElement) anyOne.
	aForeground := (aGlyph text attributesAt: 1)
			detect: [ :anAttribute | anAttribute isKindOf: BlTextForegroundAttribute ].
	self assert: (aForeground paint isKindOf: BlThemeableColor).
	self
		assert: (aForeground paint blocResolveColorForTheme: aTheme)
		equals: aTheme status notificationBadgeForeground rawColor.
	{aLabel.
		aContainer}
		do: [ :anElement | 
			| aPaint |
			aPaint := anElement background paint color.
			self assert: (aPaint isKindOf: BlThemeableColor).
			self
				assert: (aPaint blocResolveColorForTheme: aTheme)
				equals: aTheme status notificationBadgeBackground rawColor ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertClassCoderTitleFontUpdatesIn: aScripter [
	self
		assertCoderTitleFontsUpdateIn: aScripter
		targets: {[ :aStep | aStep // GtBehaviorCoderBehaviorNameId ]}
]

{ #category : #assertions }
GtThemeExamples >> assertCloseIconIn: aScripter target: aButtonTarget [
	aScripter
		checkStep: [ :aStep | 
			aStep label: 'Check the close icon and its size'.
			aButtonTarget value: aStep.
			aStep
				value: [ :aButton | 
					| anIcon |
					anIcon := aButton childNamed: #icon.
					{aButton isVisible.
						anIcon geometry class.
						aButton bounds inSpace asRectangle
							containsRect: anIcon bounds inSpace asRectangle} ]
				equals: {true.
						BlSvgPath.
						true} ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertCoderTitleFontsUpdateIn: aScripter targets: someTargets [
	| aTheme aDefaultFont aLargerFont assertFont |
	aTheme := aScripter element theme.
	aDefaultFont := aTheme header titleFont blocResolveFontForTheme: aTheme.
	assertFont := [ :aFont | 
		someTargets
			do: [ :aTarget | 
				aScripter
					checkStep: [ :aStep | 
						aStep
							label: 'Use the theme title font for the Coder title';
							onSpaceRoot.
						aTarget value: aStep.
						aStep
							// BrTextEditorParagraphElement;
							value: [ :aParagraph | 
									| aStyle |
									aStyle := self resolvedTextFontStyleOf: aParagraph at: 1.
									{aStyle resolvedFontFamilyName.
										aStyle resolvedFontSize value.
										aStyle fontWeight value} ]
								equals: {aFont familyName.
										aFont fontSize value.
										aFont fontWeight value} ] ] ].
	assertFont value: aDefaultFont.
	aLargerFont := aDefaultFont copy
			fontSize: aDefaultFont fontSize value + 5;
			yourself.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Change the title size in the active theme';
				block: [ aTheme header titleFont: aLargerFont ] ].
	assertFont value: aLargerFont.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Restore the default title font';
				block: [ aTheme header titleFont: aDefaultFont ] ]
]

{ #category : #asserting }
GtThemeExamples >> assertCollapsedMethodCoderCodeFontUpdatesIn: aScripter target: aTarget [
	| aTheme aDefaultFont aLargerFont assertFont |
	aTheme := aScripter element theme.
	aDefaultFont := aTheme editor defaultCodeFont blocResolveFontForTheme: aTheme.
	assertFont := [ :aFont | 
		aScripter
			checkStep: [ :aStep | 
				aStep label: 'Check the theme code font on the collapsed Method Coder'.
				aTarget value: aStep.
				aStep
					// GtSourceCoderCollapsedTextId;
					value: [ :aLabel | 
							| aStyle |
							aStyle := self resolvedTextFontStyleOf: aLabel at: 1.
							{aStyle resolvedFontFamilyName.
								aStyle resolvedFontSize value} ]
						equals: {aFont familyName.
								aFont fontSize value} ] ].
	assertFont value: aDefaultFont.
	aLargerFont := self
			editorCodeFontWithSize: aDefaultFont fontSize value + 5
			in: aTheme.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Increase the code font size in the active theme';
				block: [ aTheme editor defaultCodeFont: aLargerFont ] ].
	assertFont value: aLargerFont.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Restore the default code font';
				block: [ aTheme editor defaultCodeFont: aDefaultFont ] ]
]

{ #category : #asserting }
GtThemeExamples >> assertJobSummaryColorsIn: aContainer theme: aTheme [
	| summaries summary glyph background border |
	summaries := (aContainer query // GtSingleJobNotificationSummary) all.
	self assert: summaries size equals: 1.
	summary := summaries first.
	self assert: summary theme == aTheme.
	glyph := (summary query // BlTextElement) anyOne.
	self assert: glyph text asString equals: summary notifications first job label.
	self
		assert: (self resolvedTextForegroundOf: glyph)
		equals: aTheme label defaultTextForeground rawColor.
	background := summary background paint color.
	border := summary border paint color.
	self assert: (background isKindOf: BlThemeableColor).
	self assert: (border isKindOf: BlThemeableColor).
	self
		assert: (background blocResolveColorForTheme: aTheme)
		equals: aTheme default contentBackground rawColor.
	self
		assert: (border blocResolveColorForTheme: aTheme)
		equals: aTheme status notificationBadgeBackground rawColor
]

{ #category : #assertions }
GtThemeExamples >> assertLabels: someLabels foreground: aColor in: aScripter [
	someLabels
		do: [ :aString | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the foreground of ' , aString;
						onSpaceRoot;
						// BlAttributedTextElement;
						@ [ :aLabel | aLabel text asString = aString ];
						value: [ :aLabel | self resolvedTextForegroundOf: aLabel ] equals: aColor ] ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterBindingsButtonIconForegroundIn: aScripter [
	| aTheme aForeground aColorOf |
	aTheme := aScripter element theme.
	aForeground := aTheme button defaultTextForeground
			blocResolveColorForTheme: aTheme.
	aColorOf := [ :anIcon | 
		| aBackground |
		aBackground := anIcon background.
		aBackground isTransparent
			ifTrue: [ Color transparent ]
			ifFalse: [ aBackground paint color blocResolveColorForTheme: anIcon theme ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the variable bindings icon foreground';
				// #'lepiter--page-bindings-button';
				value: [ :aButton | aColorOf value: aButton icon ] equals: aForeground ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the variable bindings dropdown indicator foreground';
				// #'lepiter--page-bindings-button';
				// #iconDropdown;
				value: aColorOf equals: aForeground ]
]

{ #category : #assertions }
GtThemeExamples >> assertLepiterBindingsTableColorsIn: aScripter [
	| aTheme |
	aTheme := aScripter element theme.
	GtWorldByScripterExamples new openLepiterPageBindingsIn: aScripter.
	self
		assertLabels: #('Name' 'Value' 'Actions')
		foreground: (aTheme label metadataTextForeground
				blocResolveColorForTheme: aTheme)
		in: aScripter
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterCompositeToolSwitcherColorsIn: aScripter [
	| aTheme anIconForeground |
	aTheme := aScripter element theme.
	anIconForeground := aTheme button defaultTextForeground
			blocResolveColorForTheme: aTheme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the composite tool switcher surface';
				// #tool;
				/ #header;
				value: [ :aHeader | aHeader background paint color blocResolveColorForTheme: aHeader theme ]
					equals: (aTheme default contentBackground blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Lepiter tab glyph foreground';
				// #tool;
				/ #header;
				// BrTab;
				@ [ :aTab | aTab label asString = 'Lepiter' ];
				// #icon;
				// BlTextElement;
				value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
					equals: anIconForeground ].
	GtWorldByScripterExamples new
		visitLepiterCompositeToolTabStatesIn: aScripter
		afterEach: [ :aTarget :aColorSelector | 
			| anExpectedBackground |
			anExpectedBackground := aColorSelector = #defaultBackground
					ifTrue: [ aTheme button defaultBackground ]
					ifFalse: [ aTheme item perform: aColorSelector ].
			aScripter
				checkStep: [ :aStep | 
					aStep label: 'Check the composite tool tab background for ' , aColorSelector.
					aTarget value: aStep.
					aStep
						value: [ :aTab | aTab background paint color blocResolveColorForTheme: aTab theme ]
						equals: (anExpectedBackground blocResolveColorForTheme: aTheme) ].
			aScripter
				checkStep: [ :aStep | 
					aStep label: 'Check the Inspector tab glyph for ' , aColorSelector.
					aTarget value: aStep.
					aStep
						// #icon;
						value: [ :anIcon | anIcon background paint color blocResolveColorForTheme: anIcon theme ]
							equals: anIconForeground ] ].
	self assertLepiterInspectorDatabaseIconForegroundIn: aScripter
]

{ #category : #assertions }
GtThemeExamples >> assertLepiterEvaluatedMetaColorsIn: aScripter [
	| aTheme |
	GtWorldByScripterExamples new openEvaluatedLepiterSnippetMetaViewIn: aScripter.
	aTheme := aScripter element theme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Meta view backdrop and Coder background';
				// GtInspector;
				// GtCoderElement;
				value: [ :aCoder | 
						{aCoder parent background paint color blocResolveColorForTheme: aCoder theme.
							aCoder background paint color blocResolveColorForTheme: aCoder theme} ]
					equals: {aTheme default backdropBackground blocResolveColorForTheme: aTheme.
							aTheme default contentBackground blocResolveColorForTheme: aTheme} ].
	{GtBehaviorCoderActionsElement.
		GtFilterItemsElement}
		do: [ :aContainerClass | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the Meta view string icon foreground';
						// GtInspector;
						// GtCoderElement;
						// aContainerClass;
						// BlAttributedTextElement;
						@ [ :aGlyph | aGlyph text asString = '¶' ];
						value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
							equals: (aTheme label metadataTextForeground blocResolveColorForTheme: aTheme) ] ]
]

{ #category : #assertions }
GtThemeExamples >> assertLepiterEvaluatedRawIconsIn: aScripter [
	| aTheme aForeground |
	GtWorldByScripterExamples new openEvaluatedLepiterSnippetRawViewIn: aScripter.
	aTheme := aScripter element theme.
	aForeground := aTheme label metadataTextForeground
			blocResolveColorForTheme: aTheme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the string and number icons in the Raw inspector';
				// GtInspector;
				// #'inspector--raw-value-icon';
				value: [ :someIcons | 
						(someIcons
							collect: [ :anIcon | 
								{anIcon text asString.
									self resolvedTextForegroundOf: (anIcon childNamed: #label)} ]) asSet ]
					equals: {{'¶'.
								aForeground}.
							{'Σ'.
								aForeground}} asSet ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterInspectorDatabaseIconForegroundIn: aScripter [
	| aTheme aForeground |
	aTheme := aScripter element theme.
	aForeground := aTheme label defaultTextForeground
			blocResolveColorForTheme: aTheme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the database icon outline and glyph in the page inspector';
				// LePageDatabaseActionId;
				value: [ :aButton | 
						| anIcon anOutline aGlyph |
						anIcon := aButton icon.
						anOutline := anIcon children first.
						aGlyph := anIcon children second children first.
						{anOutline border paint color rawColor.
							self resolvedTextForegroundOf: aGlyph} ]
					equals: {aForeground.
							aForeground} ]
]

{ #category : #assertions }
GtThemeExamples >> assertLepiterInspectorSnippetsTableColorsIn: aScripter [
	| aTheme |
	aTheme := aScripter element theme.
	GtWorldByScripterExamples new selectLepiterInspectorSnippetsIn: aScripter.
	self
		assertLabels: #('Type' 'Content')
			foreground: (aTheme label metadataTextForeground
					blocResolveColorForTheme: aTheme)
			in: aScripter;
		assertLabels: #('LeTextSnippet' 'LePharoSnippet' 'A text snippet.' '42 printString')
			foreground: (aTheme label defaultTextForeground
					blocResolveColorForTheme: aTheme)
			in: aScripter.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the inspector playground resize handle';
				// LeInspectorPlaygroundResizerId;
				value: [ :aResizer | aResizer background paint color blocResolveColorForTheme: aResizer theme ]
					equals: (aTheme default contentBackground blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the composite tool switcher shadow';
				onSpaceRoot;
				value: [ :aRoot | 
						| aTabGroup aShadow |
						aTabGroup := aRoot withAllChildrenBreadthFirst
								detect: [ :anElement | 
									(anElement isKindOf: BrTabGroup)
										and: [ (anElement childNamed: #header) effect isKindOf: BlGaussianShadowEffect ] ].
						aShadow := (aTabGroup childNamed: #header) effect.
						{aShadow color isKindOf: Color.
							aShadow color} ]
					equals: {true.
							aTheme default defaultShadowColor rawColor} ]
]

{ #category : #asserting }
GtThemeExamples >> assertLepiterLinkHover: aLabel defaultPaint: aDefaultPaint hoveredPaint: aHoveredPaint in: aScripter [
	| aTheme aTarget aHoverStep |
	aTheme := aScripter element theme.
	aTarget := [ :aStep | 
		aStep
			// BrButton;
			@ [ :aButton | aButton label asString = aLabel ] ].
	aScripter
		checkStep: [ :aStep | 
			aTarget value: aStep.
			aStep
				label: 'Check the resting foreground of ' , aLabel;
				// #label;
				value: [ :aLabelElement | self resolvedTextForegroundOf: aLabelElement ]
					equals: (aDefaultPaint blocResolveColorForTheme: aTheme) ].
	aHoverStep := aScripter mouseMoveOver.
	aTarget value: aHoverStep.
	aHoverStep play.
	aScripter
		checkStep: [ :aStep | 
			aTarget value: aStep.
			aStep
				label: 'Check the hovered foreground of ' , aLabel;
				// #label;
				value: [ :aLabelElement | self resolvedTextForegroundOf: aLabelElement ]
					equals: (aHoveredPaint blocResolveColorForTheme: aTheme) ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterPageActionMenuItemColors: anItem [
	| aLabel aTheme aSurface aForeground |
	aLabel := ((anItem childNamed: #'menu--labeled') childNamed: #'menu--label')
			childNamed: #label.
	aTheme := anItem theme.
	aSurface := anItem.
	[ aSurface background isTransparent ]
		whileTrue: [ aSurface := aSurface parent ].
	aForeground := anItem isEnabled
			ifTrue: [ aTheme label defaultTextForeground ]
			ifFalse: [ aTheme button disabledTextColor ].
	self
		assert: (aSurface background paint color blocResolveColorForTheme: aSurface theme)
		equals: (aTheme default contentBackground blocResolveColorForTheme: aTheme).
	self
		assert: (self resolvedTextForegroundOf: aLabel)
		equals: (aForeground blocResolveColorForTheme: aTheme)
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterPageActionsMenuColorsIn: aScripter [
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the colors of the expanded page actions menu';
				onSpaceRoot;
				// BrMenuSteppedElement;
				do: [ :aMenu | 
					| aTheme itemRows groupLabels |
					aTheme := aMenu theme.
					self
						assert: (aMenu background paint color blocResolveColorForTheme: aTheme)
						equals: (aTheme default contentBackground blocResolveColorForTheme: aTheme).
					self
						assert: (aMenu border paint color blocResolveColorForTheme: aTheme)
						equals: (aTheme button defaultBorderColor blocResolveColorForTheme: aTheme).
					itemRows := OrderedCollection new.
					groupLabels := OrderedCollection new.
					aMenu
						allChildrenBreadthFirstDo: [ :anElement | 
							(anElement isKindOf: BrMenuLabeledItemElement)
								ifTrue: [ itemRows add: anElement ].
							((anElement isKindOf: BrLabel)
								and: [ anElement parent isKindOf: BrInfiniteListElement ])
								ifTrue: [ groupLabels add: (anElement childNamed: #label) ] ].
					self assert: groupLabels isNotEmpty.
					groupLabels
						do: [ :aLabel | 
							self
								assert: (self resolvedTextForegroundOf: aLabel)
								equals: (aTheme label metadataTextForeground blocResolveColorForTheme: aTheme) ].
					self assert: itemRows isNotEmpty.
					itemRows
						do: [ :anItem | self assertLepiterPageActionMenuItemColors: anItem ] ] ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterPageBackground: aBackgroundColor snippetForeground: aForegroundColor in: aScripter [
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Lepiter page background';
				// GtTreePagerPaneContentElement;
				value: [ :aPane | aPane background paint color blocResolveColorForTheme: aPane theme ]
					equals: aBackgroundColor ].
	{LeTextCoderSnippetElement.
		LePharoSnippetElement}
		do: [ :aSnippetClass | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the editor foreground of ' , aSnippetClass name;
						// aSnippetClass;
						// BrTextEditorParagraphElement;
						value: [ :aParagraph | aParagraph defaultTextColor blocResolveColorForTheme: aParagraph theme ]
							equals: aForegroundColor ] ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterPageTitleAddButtonColorsIn: aScripter [
	| aTheme aMenuColor |
	aTheme := aScripter element theme.
	aMenuColor := aTheme header secondaryBackgroundColor
			blocResolveColorForTheme: aTheme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the add-snippet button colors';
				// LePageEditableTitleElement;
				// #addButton;
				do: [ :aButton | 
					self
						assert: (aButton background paint color blocResolveColorForTheme: aTheme)
						equals: (aTheme default contentBackground blocResolveColorForTheme: aTheme).
					self
						assert: ((aButton childNamed: #icon) background paint color
								blocResolveColorForTheme: aTheme)
						equals: (aTheme button defaultTextForeground
								blocResolveColorForTheme: aTheme) ] ].
	aScripter
		mouseMoveOverStep: [ :aStep | 
			aStep
				label: 'Hover over the add-snippet button';
				// LePageEditableTitleElement;
				// #addButton ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the hovered plus color';
				// LePageEditableTitleElement;
				// #addButton;
				value: [ :aButton | 
						(aButton childNamed: #icon) background paint color
							blocResolveColorForTheme: aTheme ]
					equals: (aTheme button hoveredTextColor blocResolveColorForTheme: aTheme) ].
	aScripter
		clickStep: [ :aStep | 
			aStep
				label: 'Open the add-snippet menu';
				// LePageEditableTitleElement;
				// #addButton ].
	aScripter
		mouseMoveOverStep: [ :aStep | 
			aStep
				label: 'Move the pointer into the add-snippet menu';
				onSpaceRoot;
				// GtStreamingSpotterElement ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the add-snippet menu and its handle colors';
				onSpaceRoot;
				// BrMenuSteppedElement;
				do: [ :aMenu | 
					| aHandle |
					self assert: aMenu theme == aTheme.
					self
						assert: (aMenu background paint color blocResolveColorForTheme: aMenu theme)
						equals: aMenuColor.
					aHandle := (aMenu query / BrButton) anyOne.
					self
						assert: (aHandle background paint color blocResolveColorForTheme: aHandle theme)
						equals: aMenuColor.
					self
						assert: ((aHandle childNamed: #icon) background paint color
								blocResolveColorForTheme: aHandle theme)
						equals: (aTheme button defaultTextForeground
								blocResolveColorForTheme: aTheme) ] ].
	aScripter
		keyPressStep: [ :aStep | 
			aStep
				label: 'Close the add-snippet menu';
				key: BlKeyboardKey escape ].
	GtWorldByScripterExamples new
		clickOnLepiterPageTitle: aScripter model page
		atPagerPaneIndex: 1
		scripter: aScripter
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterPageTitleBackground: aColor focused: isFocused hovered: isHovered in: aScripter [
	| aStateLabel aTheme aShadowColor |
	aStateLabel := isFocused
			ifTrue: [ 'focused' ]
			ifFalse: [ isHovered ifTrue: [ 'hovered' ] ifFalse: [ 'at rest' ] ].
	aTheme := aScripter element theme.
	aShadowColor := isFocused
			ifTrue: [ aTheme default focusedShadowColor ]
			ifFalse: [ isHovered ifTrue: [ aTheme default defaultShadowColor ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the page title and add button ' , aStateLabel;
				// LePageEditableTitleElement;
				do: [ :aTitle | 
					| anEditor |
					anEditor := aTitle titleElement.
					self
						assert: (anEditor states hasState: BlElementState focused)
						equals: isFocused.
					self
						assert: (anEditor states hasState: BlElementState hovered)
						equals: isHovered.
					self
						assert: (anEditor background paint color blocResolveColorForTheme: anEditor theme)
						equals: aColor.
					self
						assert: (aTitle childNamed: #addButton) isVisible
						equals: (isFocused or: [ isHovered ]).
					aShadowColor
						ifNil: [ self assert: anEditor effect class equals: BlNullEffect ]
						ifNotNil: [ self assert: anEditor effect class equals: BlGaussianShadowEffect.
							self
								assert: (anEditor effect color pixelValueForDepth: 32)
								equals: (aShadowColor pixelValueForDepth: 32) ] ] ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterPageTitleBackground: aColor in: aScripter [
	| aTheme aDefaultFocusShadow |
	GtWorldByScripterExamples new
		visitLepiterPageTitleStatesIn: aScripter
		afterEach: [ :isFocused :isHovered | 
			self
				assertLepiterPageTitleBackground: aColor
				focused: isFocused
				hovered: isHovered
				in: aScripter ].
	aTheme := aScripter element theme.
	aDefaultFocusShadow := aTheme default focusedShadowColor rawColor.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Change the shadow color while the title has focus';
				block: [ aTheme default focusedShadowColor: Color magenta ] ].
	self
		assertLepiterPageTitleBackground: aColor
		focused: true
		hovered: false
		in: aScripter.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Restore the theme shadow color';
				block: [ aTheme default focusedShadowColor: aDefaultFocusShadow ] ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterPageTitleFont: aFont in: aScripter [
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the page title font';
				// LePageEditableTitleElement;
				// BrTextEditorParagraphElement;
				value: [ :aParagraph | 
						| aStyle |
						aStyle := BlTextFontAndStyleBuilder new.
						(aParagraph text attributesAt: 1)
							do: [ :anAttribute | anAttribute applyOnFontAndStyleBuilder: aStyle theme: aParagraph theme ].
						{aStyle resolvedFontFamilyName.
							aStyle resolvedFontSize value.
							aStyle fontWeight value} ]
					equals: {aFont familyName.
							aFont fontSize value.
							aFont fontWeight value} ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterPageTitleFontUpdatesIn: aScripter [
	| aTheme aDefaultFont aCustomFont |
	aTheme := aScripter element theme.
	aDefaultFont := aTheme header titleFont blocResolveFontForTheme: aTheme.
	self assertLepiterPageTitleFont: aDefaultFont in: aScripter.
	aCustomFont := BlFont new
			familyName: 'Source Sans Pro';
			fontSize: 31;
			fontWeight: BlFontWeight normal;
			yourself.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Change the title font in the active theme';
				block: [ aTheme header titleFont: aCustomFont ] ].
	self assertLepiterPageTitleFont: aCustomFont in: aScripter.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Restore the default title font';
				block: [ aTheme header titleFont: aDefaultFont ] ]
]

{ #category : #assertions }
GtThemeExamples >> assertLepiterPharoSnippetExpanderColorsIn: aScripter [
	| aTheme aFadedColor |
	aTheme := aScripter element theme.
	aFadedColor := aTheme button fadedBackgroundColor
			blocResolveColorForTheme: aTheme.
	self assertPharoSnippetExpander: aFadedColor in: aScripter.
	aScripter
		mouseMoveOverStep: [ :aStep | 
			aStep
				label: 'Hover over the Pharo snippet';
				// LePharoSnippetElement ].
	self assertPharoSnippetExpander: aFadedColor in: aScripter.
	aScripter
		clickStep: [ :aStep | 
			aStep
				label: 'Focus the Pharo snippet editor';
				// LePharoSnippetElement;
				// BrEditor ].
	self
		assertPharoSnippetExpander: (aTheme button focusedFadedBackgroundColor blocResolveColorForTheme: aTheme)
		in: aScripter
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterSnippetBackground: aBackgroundColor shadowColor: aShadowColor of: aSnippetClass in: aScripter [
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the background of ' , aSnippetClass name;
				// aSnippetClass;
				// #snippetContainer;
				value: [ :aContainer | aContainer background paint color blocResolveColorForTheme: aContainer theme ]
					equals: aBackgroundColor ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the shadow color of ' , aSnippetClass name;
				// aSnippetClass;
				// #snippetContainer;
				value: [ :aContainer | aContainer effect color pixelValueForDepth: 32 ]
					equals: ((aShadowColor blocResolveColorForTheme: aScripter element theme)
							pixelValueForDepth: 32) ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertLepiterSnippetDecorationBackgroundsIn: aScripter [
	| aTheme aColor |
	aTheme := aScripter element theme.
	aColor := aTheme default contentBackground blocResolveColorForTheme: aTheme.
	GtWorldByScripterExamples new
		visitLepiterSnippetDecorationButtonStatesIn: aScripter
		afterEach: [ :aLabel :aButtonTarget :isHovered | 
			aScripter
				checkStep: [ :aStep | 
					aStep label: 'Check the colors of the ' , aLabel.
					aButtonTarget value: aStep.
					aStep
						value: [ :aButton | 
							| anIcon |
							anIcon := aButton childNamed: #icon.
							{aButton isVisible.
								aButton states hasState: BlElementState hovered.
								aButton background paint color blocResolveColorForTheme: aButton theme.
								anIcon geometry class.
								anIcon background paint color blocResolveColorForTheme: aButton theme} ]
						equals: {true.
								isHovered.
								aColor.
								BlSvgPath.
								(isHovered
									ifTrue: [ aTheme button hoveredTextColor ]
									ifFalse: [ aTheme button defaultTextForeground ])
									blocResolveColorForTheme: aTheme} ].
			aLabel = 'remove-snippet button'
				ifTrue: [ self assertCloseIconIn: aScripter target: aButtonTarget ] ]
]

{ #category : #assertions }
GtThemeExamples >> assertLepiterTreePagerConfigurationColorsIn: aScripter [
	| aTheme aForeground aThumbColor thumbTarget previewTarget |
	aTheme := aScripter element theme.
	aForeground := aTheme label defaultTextForeground
			blocResolveColorForTheme: aTheme.
	aThumbColor := aTheme button fadedBackgroundColor
			blocResolveColorForTheme: aTheme.
	previewTarget := [ :aStep | 
		aStep
			// GtTreePagerScrollbarElement;
			// GtTreePagerPaneScrollPreviewElement ].
	aScripter
		checkStep: [ :aStep | 
			aStep label: 'Show the selected pane with the selection color'.
			previewTarget value: aStep.
			aStep
				value: [ :aPreview | 
					{aPreview states hasState: BlElementState selected.
						aPreview background paint color blocResolveColorForTheme: aPreview theme} ]
				equals: {true.
						aTheme button focusedFadedBackgroundColor blocResolveColorForTheme: aTheme} ].
	thumbTarget := [ :aStep | 
		aStep
			// GtTreePagerScrollbarElement;
			// BlHorizontalScrollbarElement;
			/ #thumb ].
	aScripter
		checkStep: [ :aStep | 
			aStep label: 'Check the resting pager thumb color'.
			thumbTarget value: aStep.
			aStep
				value: [ :aThumb | aThumb background paint color blocResolveColorForTheme: aThumb theme ]
				equals: aThumbColor ].
	aScripter
		mouseMoveOverStep: [ :aStep | 
			aStep label: 'Hover over the pager thumb'.
			thumbTarget value: aStep ].
	aScripter
		checkStep: [ :aStep | 
			aStep label: 'Check the hovered pager thumb color'.
			thumbTarget value: aStep.
			aStep
				value: [ :aThumb | 
					{aThumb states hasState: BlElementState hovered.
						aThumb background paint color blocResolveColorForTheme: aThumb theme} ]
				equals: {true.
						aTheme button hoveredFadedBackgroundColor blocResolveColorForTheme: aTheme} ].
	aScripter mouseDown
		label: 'Press the pager thumb';
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep label: 'Check the pressed pager thumb color'.
			thumbTarget value: aStep.
			aStep
				value: [ :aThumb | 
					{aThumb states hasState: BlElementState pressed.
						aThumb background paint color blocResolveColorForTheme: aThumb theme} ]
				equals: {true.
						aTheme button pressedFadedBackgroundColor blocResolveColorForTheme: aTheme} ].
	aScripter mouseUp
		label: 'Release the pager thumb';
		play.
	aScripter
		mouseMoveOverStep: [ :aStep | 
			aStep label: 'Hover over the pane preview'.
			previewTarget value: aStep ].
	aScripter
		checkStep: [ :aStep | 
			aStep label: 'Show the selected pane color on hover'.
			previewTarget value: aStep.
			aStep
				value: [ :aPreview | 
					{aPreview states hasState: BlElementState selected.
						aPreview states hasState: BlElementState hovered.
						aPreview background paint color blocResolveColorForTheme: aPreview theme} ]
				equals: {true.
						true.
						aTheme button focusedFadedBackgroundColor blocResolveColorForTheme: aTheme} ].
	GtWorldByScripterExamples new openLepiterTreePagerConfigurationIn: aScripter.
	self
		assertLabels: #('Number of visible columns')
		foreground: aForeground
		in: aScripter.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the displayed number of columns';
				onSpaceRoot;
				// #'tree-pager--visible-columns-value';
				/ #label;
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
					equals: aForeground ]
]

{ #category : #asserting }
GtThemeExamples >> assertLink: aLabel defaultPaint: aDefaultPaint hoveredPaint: aHoveredPaint hasIcon: hasIcon in: aScripter [
	| aTarget aHoverStep |
	aTarget := [ :aStep | 
		aStep
			// BrButton;
			@ [ :aButton | aButton label asString = aLabel ] ].
	self
		assertLink: aLabel
		target: aTarget
		paint: aDefaultPaint
		hasIcon: hasIcon
		in: aScripter.
	aHoverStep := aScripter mouseMoveOver.
	aTarget value: aHoverStep.
	aHoverStep play.
	self
		assertLink: aLabel
		target: aTarget
		paint: aHoveredPaint
		hasIcon: hasIcon
		in: aScripter
]

{ #category : #asserting }
GtThemeExamples >> assertLink: aLabel target: aTarget paint: anExpectedPaint hasIcon: hasIcon in: aScripter [
	| anExpectedColor |
	anExpectedColor := anExpectedPaint
			blocResolveColorForTheme: aScripter element theme.
	aScripter
		checkStep: [ :aStep | 
			aTarget value: aStep.
			aStep
				label: 'Check the foreground of ' , aLabel;
				// #label;
				value: [ :aLabelElement | self resolvedTextForegroundOf: aLabelElement ]
					equals: anExpectedColor ].
	hasIcon
		ifTrue: [ aScripter
				checkStep: [ :aStep | 
					aTarget value: aStep.
					aStep
						label: 'Check the icon fill of ' , aLabel;
						// #icon;
						value: [ :anIcon | anIcon background paint color blocResolveColorForTheme: anIcon theme ]
							equals: anExpectedColor ] ]
]

{ #category : #asserting }
GtThemeExamples >> assertNotificationCardColorsIn: aScripter [
	| aCard aTheme aBackground aBorder |
	aCard := (aScripter root query // GtNotificationBorderElement) anyOne.
	aTheme := aCard theme.
	aBackground := aCard background paint color.
	aBorder := aCard borderElement border paint color.
	self assert: (aBackground isKindOf: BlThemeableColor).
	self assert: (aBorder isKindOf: BlThemeableColor).
	self
		assert: (aBackground blocResolveColorForTheme: aTheme)
		equals: aTheme default contentBackground rawColor.
	self
		assert: (aBorder blocResolveColorForTheme: aTheme)
		equals: aTheme default subtleBorderColor rawColor
]

{ #category : #asserting }
GtThemeExamples >> assertNotificationDismissIconColorIn: aList [
	| aDebugNotification aButton anIcon aForeground |
	aDebugNotification := (aList query // GtNotificationDebugSessionElement) anyOne.
	aButton := aDebugNotification borderElement childNamed: #closeButton.
	anIcon := aButton childNamed: #icon.
	self assert: (anIcon geometry isKindOf: BlSvgPath).
	aForeground := anIcon background paint color.
	self
		assert: (aForeground blocResolveColorForTheme: anIcon theme)
		equals: aButton theme button defaultTextForeground rawColor
]

{ #category : #asserting }
GtThemeExamples >> assertNotificationProgressColorsIn: aList [
	| progressElements |
	progressElements := (aList query // BrProgress) all.
	self assert: progressElements size equals: 6.
	progressElements
		do: [ :aProgress | 
			| aTheme aLabel anAptitude aTrack aFill aBorder |
			aTheme := aProgress theme.
			aLabel := aProgress childNamed: #label.
			self
				assert: (self resolvedTextForegroundOf: aLabel)
				equals: aTheme label defaultTextForeground rawColor.
			anAptitude := aProgress aptitude looks
					detect: [ :each | each isKindOf: BrGlamorousProgressBarAptitude ].
			anAptitude updateContainerBackground.
			aTrack := anAptitude container background paint.
			self
				assert: (aTrack stops allSatisfy: [ :each | each value isKindOf: BlThemeableColor ]).
			self
				assert: (aTrack stops collect: [ :each | each value rawColor ])
				equals: {aTheme button defaultBackground rawColor.
						aTheme button defaultBorderColor rawColor.
						aTheme button defaultBackground rawColor}.
			aFill := anAptitude bar background paint color.
			aBorder := anAptitude container border paint color.
			self
				assert: (aFill blocResolveColorForTheme: aTheme)
				equals: aTheme button defaultTextColor rawColor.
			self
				assert: (aBorder blocResolveColorForTheme: aTheme)
				equals: aTheme button defaultBorderColor rawColor ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertPaneDropdownShadowsIn: aScripter triggerId: anId [
	GtWorldByScripterExamples new
		visitPaneDropdownStatesIn: aScripter
		triggerId: anId
		afterEach: [ :isExpanded | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the pane dropdown trigger shadow';
						onSpaceRoot;
						// anId;
						value: [ :aButton | aButton effect class ]
							equals: (isExpanded ifTrue: [ BlNullEffect ] ifFalse: [ BlGaussianShadowEffect ]) ].
			isExpanded
				ifTrue: [ aScripter
						checkStep: [ :aStep | 
							aStep
								label: 'Check the expanded pane dropdown handle has no shadow';
								onSpaceRoot;
								// BrMenuSteppedElement;
								/ BrButton;
								value: [ :aHandle | aHandle effect class ] equals: BlNullEffect ] ] ]
]

{ #category : #assertions }
GtThemeExamples >> assertPharoSnippetExpander: aColor in: aScripter [
	| aTheme anExpectedWidth |
	aTheme := aScripter element theme.
	anExpectedWidth := aTheme button expanderWidth
			blocResolveNumberForTheme: aTheme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Pharo snippet expander width and color';
				// LePharoSnippetElement;
				/ #content;
				/ #snippetContainer;
				value: [ :aContainer | 
						| anExpander |
						anExpander := aContainer children first.
						{anExpander width.
							anExpander background paint color
								blocResolveColorForTheme: anExpander theme} ]
					equals: {anExpectedWidth.
							aColor} ]
]

{ #category : #'asserting - theme' }
GtThemeExamples >> assertTreePagerPaneButtonColorsIn: aScripter [
	| aTheme aBackground aForeground |
	aTheme := aScripter element theme.
	aBackground := aTheme default contentBackground
			blocResolveColorForTheme: aTheme.
	aForeground := aTheme button defaultTextForeground
			blocResolveColorForTheme: aTheme.
	{#'tree-pager--maximize-pane-button'.
		#'tree-pager--dropdown-menu-button'}
		do: [ :anId | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the pane button colors for ' , anId;
						// anId;
						value: [ :aButton | 
								| iconColors |
								iconColors := OrderedCollection new.
								aButton
									allChildrenBreadthFirstDo: [ :anElement | 
										(anElement geometry isKindOf: BlSvgPath)
											ifTrue: [ iconColors
													add: (anElement background paint color blocResolveColorForTheme: anElement theme) ] ].
								{aButton isVisible and: [ aButton parent isVisible ].
									aButton background paint color blocResolveColorForTheme: aButton theme.
									iconColors asArray} ]
							equals: {true.
									aBackground.
									{aForeground}} ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the alignment of the pane dropdown icon';
				// #'tree-pager--dropdown-menu-button';
				value: [ :aButton | 
						| anIcon |
						anIcon := aButton childNamed: #icon.
						{anIcon size.
							anIcon bounds inSpace center - aButton bounds inSpace center} ]
					equals: {16 @ 16.
							0 @ 1} ]
]

{ #category : #examples }
GtThemeExamples >> assertWorldMenuIconColorsIn: aScripter [
	| someIconPaintCounts aForeground |
	someIconPaintCounts := {'Page' -> 2.
			'Knowledge bases' -> 2.
			'Coder' -> 1.
			'Git' -> 1.
			'Code changes' -> 3.
			'Monitor' -> 1.
			'Transcript' -> 1}.
	aForeground := aScripter element theme label defaultTextForeground rawColor.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The world menu tool icons use the theme foreground';
				onSpaceRoot;
				// GtToolsMenu;
				value: [ :aMenu | 
						someIconPaintCounts
							collect: [ :aCase | 
								| aCard somePaints |
								aCard := aMenu children
										detect: [ :each | 
											each
												childNamed: #cardLabel
												ifFound: [ :aLabel | aLabel text asString = aCase key ]
												ifNone: [ false ] ].
								somePaints := OrderedCollection new.
								(aCard childNamed: #cardIcon)
									withAllChildrenBreadthFirstDo: [ :anElement | 
										(anElement background isKindOf: BlPaintBackground)
											ifTrue: [ somePaints
													add: (anElement background paint color blocResolveColorForTheme: anElement theme) ].
										anElement border isVisible
											ifTrue: [ somePaints
													add: (anElement border paint color blocResolveColorForTheme: anElement theme) ].
										(anElement isKindOf: BlTextElement)
											ifTrue: [ somePaints add: (self resolvedTextForegroundOf: anElement) ] ].
								aCase key -> somePaints asArray ] ]
					equals: (someIconPaintCounts
							collect: [ :aCase | aCase key -> (Array new: aCase value withAll: aForeground) ]) ]
]

{ #category : #asserting }
GtThemeExamples >> assertWorldSpotterSearchFieldIn: aScripter [
	| aTheme |
	aTheme := aScripter element theme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the borderless Spotter search editor with focus';
				onSpaceRoot;
				// GtStreamingSpotterSearchField;
				value: [ :anEditor | 
						{anEditor text isEmpty.
							anEditor geometry class.
							anEditor border.
							anEditor effect class.
							anEditor effect color blocResolveColorForTheme: anEditor theme} ]
					equals: {true.
							BlRoundedRectangleGeometry.
							BlBorder empty.
							BlGaussianShadowEffect.
							aTheme default focusedShadowColor blocResolveColorForTheme: aTheme} ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Spotter ghost text foreground';
				onSpaceRoot;
				// GtStreamingSpotterSearchField;
				// BlAttributedTextElement;
				@ [ :aGlyph | aGlyph text asString = 'Search…' ];
				value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
					equals: (aTheme label metadataTextForeground blocResolveColorForTheme: aTheme) ].
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Move focus away from the Spotter search editor';
				onSpaceRoot;
				// GtStreamingSpotterSearchField;
				block: [ :anEditor | anEditor loseFocus ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the borderless Spotter search editor without focus';
				onSpaceRoot;
				// GtStreamingSpotterSearchField;
				value: [ :anEditor | 
						{anEditor border.
							anEditor effect color blocResolveColorForTheme: anEditor theme} ]
					equals: {BlBorder empty.
							aTheme default defaultShadowColor blocResolveColorForTheme: aTheme} ].
	aScripter requestFocus
		onSpaceRoot;
		// GtStreamingSpotterSearchField;
		play
]

{ #category : #assertions }
GtThemeExamples >> assertWorldTabColorsIn: aScripter [
	| aTheme aForeground aPageTitle |
	aTheme := aScripter element theme.
	aForeground := aTheme label defaultTextForeground
			blocResolveColorForTheme: aTheme.
	aPageTitle := aScripter model page title.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the World tab title';
				// GtWorldTabGroupId;
				/ #header;
				// BrTab;
				@ [ :aTab | aTab label asString = aPageTitle ];
				/ #label;
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
					equals: aForeground ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Lepiter World tab icon outline and glyph';
				// GtWorldTabGroupId;
				value: [ :aTabGroup | 
						| anIcon anOutline aGlyph |
						anIcon := aTabGroup tabs second widget childNamed: #icon.
						anOutline := anIcon children first.
						aGlyph := anIcon children second children first.
						{anOutline border paint color blocResolveColorForTheme: anOutline theme.
							self resolvedTextForegroundOf: aGlyph} ]
					equals: {aForeground.
							aForeground} ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the World Home icon';
				// GtWorldTabGroupId;
				/ #header;
				// BrTab;
				@ [ :aTab | aTab label asString = 'Home' ];
				// #icon;
				// BlTextElement;
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
					equals: aForeground ]
]

{ #category : #examples }
GtThemeExamples >> asyncWidgetRenderingForegroundWithTheme: aTheme [
	| aScripter aWidget |
	aWidget := BrAsyncWidgetExamples new basicAsyncWidget.
	aWidget
		matchParent;
		strategy: BrAsyncElementFutureNeverUpdateStrategy new;
		stencil: [ BlElement new ].
	aScripter := BlScripter new extent: 360 @ 120.
	aScripter root theme: aTheme.
	aScripter element: aWidget.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the async widget rendering label foreground';
				// BrLabel;
				@ [ :aLabel | aLabel text asString beginsWith: 'Rendering' ];
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel aptitude label ]
					equals: (aTheme label metadataTextForeground blocResolveColorForTheme: aTheme) ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> baselinePackageExpanderBackgroundWithTheme: aTheme [
	| aCoder aPane aScripter |
	aCoder := GtPharoMethodCoder
			forMethod: BaselineOfGToolkitObjectClipboard >> #baseline:.
	aPane := BrVerticalPane new
			matchParent;
			theme: aTheme;
			background: aTheme default contentBackground;
			addChild: aCoder asExpandedOnlyElement;
			yourself.
	aScripter := BlScripter new
			extent: 710 @ 590;
			element: aPane.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter
		clickStep: [ :aStep | 
			aStep
				label: 'Expand the baseline package';
				id: GtSourceCoderEmbeddedExpanderToggleId ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The package expander uses the editor theme content background';
				// GtPharoPackageCoderElement;
				value: [ :anExpander | anExpander background paint color blocResolveColorForTheme: anExpander theme ]
					equals: aTheme default contentBackground rawColor ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The class title uses the theme label foreground';
				// GtPharoPackageCoderElement;
				// GtClassCardElement;
				// BlShrinkingTextElement;
				@ [ :aTitle | aTitle text asString = 'GtObjectClipboard' ];
				value: [ :aTitle | self resolvedTextForegroundOf: aTitle ]
					equals: aTheme label defaultTextForeground rawColor ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> baselinePackageOccurrenceHighlightWithTheme: aTheme [
	| aMethod aSource aPackageName aFirst aSecond aScripter |
	aMethod := BaselineOfGToolkit4Ruby >> #baseline:.
	aSource := aMethod sourceCode.
	aPackageName := 'SmaCC_Mysql'.
	aFirst := aSource findString: aPackageName.
	aSecond := aSource findString: aPackageName startingAt: aFirst + 1.
	aScripter := GtPharoDynamicHighlightStylerExamples new
			scripterForBlock: [ (GtPharoMethodCoder forMethod: aMethod) asCoderViewModel ].
	aScripter space windowExtent: 700 @ 195.
	aScripter element
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Move the cursor into the package name';
				action: [ :aViewModel | aViewModel moveCursorTo: aFirst + 1 ];
				onModel ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Both package occurrences use the editor highlight';
				id: GtSourceCoderEditorId;
				value: [ :anEditor | 
						{aFirst.
							aSecond}
							collect: [ :aPosition | 
								| someHighlights |
								someHighlights := (anEditor text attributesAt: aPosition)
										select: [ :each | each isKindOf: GtPharoDynamicHighlightAttribute ].
								(someHighlights
									collect: [ :anAttribute | 
										| aStyle |
										aStyle := BlTextFontAndStyleBuilder new.
										anAttribute applyOnFontAndStyleBuilder: aStyle theme: anEditor theme.
										aStyle background ]) asSet ] ]
					equals: (Array
							new: 2
							withAll: (Set with: aTheme editor occurrenceHighlight rawColor)) ].
	^ aScripter
]

{ #category : #'examples - coder' }
GtThemeExamples >> behaviorDefinitionSlotBackgroundWithTheme: aTheme [
	| aScripter aFieldId aBackground slotTarget assertSlot |
	aScripter := GtBehaviorDefinitionCoderByScripterExamples new
			behaviorDefinitionScripter_ExpandHeader.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the theme to the expanded class definition';
				block: [ aScripter root
						theme: aTheme;
						background: aTheme default contentBackground ] ].
	aFieldId := GtMagritteFieldElementId new
			description: GtBehaviorCreationForm new slotsDescription.
	aBackground := aTheme default contentBackground
			blocResolveColorForTheme: aTheme.
	slotTarget := [ :aStep | 
		aStep
			// aFieldId;
			// BrEditor;
			@ [ :anEditor | anEditor text asString = 'instVarA' ] ].
	assertSlot := [ :aLabel :isFocused | 
		aScripter
			checkStep: [ :aStep | 
				aStep label: aLabel.
				slotTarget value: aStep.
				aStep
					value: [ :anEditor | 
						{anEditor hasFocus.
							anEditor background paint color blocResolveColorForTheme: anEditor theme} ]
					equals: {isFocused.
							aBackground} ] ].
	assertSlot value: 'Check the instance slot background at rest' value: false.
	aScripter
		clickStep: [ :aStep | 
			aStep label: 'Focus the instance slot'.
			slotTarget value: aStep ].
	assertSlot value: 'Check the focused instance slot background' value: true.
	^ aScripter
]

{ #category : #assertions }
GtThemeExamples >> constantColorRoles [
	^ #(#(default #(appBackground contentBackground backdropBackground backdropEmphasisBackground navigationBackground defaultShadowColor focusedShadowColor primaryBorderColor strongBorderColor newsBackgroundColor subtleBorderColor expandCollapseTriangleBackgroundColor shadowColor)) #(header #(defaultBackgroundColor textMarkupColor disabledTextColor defaultTextColor secondaryBackgroundColor)) #(button #(disabledBackgroundColor defaultBackground disabledTextColor pressedBorderColor defaultBorderColor defaultTextColor hoveredBorderColor pressedTextColor hoveredTextColor textHighlightColor fadedBackgroundColor focusedFadedBackgroundColor disabledBorderColor)) #(editor #(pharoDeclaredVariableForeground pharoUndeclaredVariableForeground pharoSelfVariableForeground pharoSuperVariableForeground pharoThisContextVariableForeground pharoPragmaForeground pharoReturnArrowForeground pharoStringLiteralForeground pharoSymbolLiteralForeground pharoNumberLiteralForeground pharoNilLiteralForeground pharoBooleanLiteralForeground pharoCharacterLiteralForeground pharoCommentForeground pharoErrorTokenForeground enabledBreakpointForeground enabledBreakpointBackground disabledBreakpointForeground disabledBreakpointBackground borderColor focusedBorderColor focusedReadOnlyTextForeground completionPreviewBackground occurrenceHighlight sourceReferenceHighlight programCounterHighlight)) #(item #(selectedColor deselectedColor hoveredColor defaultColor focusedBorderColor pressedColor)) #(status #(successBackgroundColor successBorderColor neutralBackgroundColor incompleteBackgroundColor neutralBorderColor errorBorderColor errorBackgroundColor failureBorderColor paleErrorBackgroundColor notExecutedBackgroundColor failureBackgroundColor changesBackgroundColor errorTextForeground successTextForeground)) #(link #(color errorColor hoveredColor hoveredErrorColor)) #(markup #(foreground background codeFenceForeground)) #(columnedList #(headerBackgroundColor sortableHeaderHoveredBackgroundColor)) #(diffElement #(deletedLineBackgroundColor deletedTextBackgroundColor addedLineBackgroundColor addedTextBackgroundColor unchangedSideBackgroundColor connectorBackgroundColor borderColor editorBorderColor editorBackgroundColor selectedBorderColor labelForegroundColor)))
]

{ #category : #examples }
GtThemeExamples >> credentialInputBordersWithTheme: aTheme [
	| aScripter |
	aScripter := BlScripter new extent: 520 @ 160.
	aScripter root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter
		element: GtNotificationIcebergCredentialsExamples new basicPlaintextCredentialsElement.
	#(#usernameInput #passwordInput)
		do: [ :anId | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Credential input uses the subtle border color';
						id: anId;
						value: [ :anInput | anInput border paint color blocResolveColorForTheme: anInput theme ]
							equals: aTheme default subtleBorderColor rawColor ] ].
	^ aScripter
]

{ #category : #'examples - debugger' }
GtThemeExamples >> debuggerBreakpointMenuColorsWithTheme: aTheme [
	| aBreakpoint aMenu aScripter |
	aBreakpoint := Breakpoint basicNew
			once: true;
			enabled: true.
	aMenu := GtDebuggerBreakpointMenu on: aBreakpoint coderModel: nil.
	aScripter := BlScripter new
			element: (BrFrame new
					matchParent;
					addChild: aMenu;
					theme: aTheme).
	aScripter mouseMoveOver
		// BrButton;
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The breakpoint marker uses the themed hover background';
				// BrButton;
				value: [ :aButton | aButton background paint color blocResolveColorForTheme: aButton theme ]
					equals: (aTheme button hoveredFadedBackgroundColor blocResolveColorForTheme: aTheme) ].
	aScripter mouseDown play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The breakpoint marker uses the themed pressed background';
				// BrButton;
				value: [ :aButton | aButton background paint color blocResolveColorForTheme: aButton theme ]
					equals: (aTheme button pressedFadedBackgroundColor blocResolveColorForTheme: aTheme) ].
	aScripter mouseMove
		to: 80 @ 50;
		play.
	aScripter mouseUp play.
	aScripter mouseMoveOver
		// BrButton;
		play.
	^ aScripter
]

{ #category : #'examples - debugger' }
GtThemeExamples >> debuggerDetailsPaneColorsWithTheme: aTheme [
	| aScripter |
	aScripter := self debuggerLongMethodScripterWithTheme: aTheme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The debugger details pane uses the content background';
				// #detailsPane;
				// #'phlow-composite--tab-group';
				value: [ :aTabGroup | aTabGroup background paint color blocResolveColorForTheme: aTabGroup theme ]
					equals: (aTheme default contentBackground blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The variables group header uses the metadata foreground';
				// #detailsPane;
				// BrLabel;
				@ [ :aLabel | aLabel text asString = 'implicit' ];
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel children first ]
					equals: (aTheme label metadataTextForeground blocResolveColorForTheme: aTheme) ].
	^ aScripter
]

{ #category : #'examples - debugger' }
GtThemeExamples >> debuggerExecutionButtonColorsWithTheme: aTheme [
	| aScripter |
	aScripter := self debuggerLongMethodScripterWithTheme: aTheme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Step Over uses the enabled button background';
				// GtMoldableDebuggerToolbarElementId;
				// #stepOver;
				value: [ :aButton | 
						{aButton debuggingAction canBeDirectlyRun.
							aButton background paint color blocResolveColorForTheme: aButton theme} ]
					equals: {true.
							aTheme button defaultBackground blocResolveColorForTheme: aTheme} ].
	^ aScripter
]

{ #category : #'examples - debugger' }
GtThemeExamples >> debuggerLongMethodScripterWithTheme: aTheme [
	| aScripter |
	aScripter := GtScripterDebuggerExamples new scripterStepOverInALongMethod.
	aScripter element theme: aTheme.
	aScripter root theme: aTheme.
	aScripter pulse.
	^ aScripter
]

{ #category : #debugger }
GtThemeExamples >> debuggerObjectStateComparisonPaintsWithTheme: aTheme [
	| aPane aScripter aForeground aBorder |
	aPane := (GtDebuggerDiffObjectStateComparisonStencil new
			fromValue: 1;
			toValue: 2;
			create)
			theme: aTheme;
			background: aTheme default contentBackground.
	aScripter := BlScripter new element: aPane.
	aForeground := aTheme label defaultTextForeground
			blocResolveColorForTheme: aTheme.
	aBorder := aTheme default subtleBorderColor blocResolveColorForTheme: aTheme.
	self
		assertLabels: #('From: 1' 'To: 2')
		foreground: aForeground
		in: aScripter.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The comparison panes use the subtle border color';
				value: [ :aComparison | 
						| aStatePanes |
						aStatePanes := aComparison children second children first children first
								children.
						aStatePanes asArray
							collect: [ :each | each border paint color blocResolveColorForTheme: each theme ] ]
					equals: {aBorder.
							aBorder} ].
	^ aScripter
]

{ #category : #'examples - debugger' }
GtThemeExamples >> debuggerProgramCounterHighlightWithTheme: aTheme [
	| aScripter |
	aScripter := self debuggerLongMethodScripterWithTheme: aTheme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The running expression uses the program counter highlight';
				// (GtExpandableContextMethodCoderId indexed: 1);
				// GtSourceCoderEditorId;
				value: [ :anEditor | 
						| aRange anAttribute |
						aRange := anEditor textualCoderViewModel programCounterRange.
						anAttribute := (anEditor text attributesAt: aRange first)
								detect: [ :each | 
									(each isKindOf: BlTextHighlightAttribute)
										and: [ each id = GtSourceCoderViewModel debuggerTextHighlightId ] ].
						anAttribute paint blocResolveColorForTheme: anEditor theme ]
					equals: aTheme editor programCounterHighlight rawColor ].
	^ aScripter
]

{ #category : #debugger }
GtThemeExamples >> debuggerRedirectInputPaintsWithTheme: aTheme [
	| aPane aScripter anEditor aBorder aFocusedBorder aForeground |
	aPane := GtZnClientExceptionRetryElement new
			theme: aTheme;
			background: aTheme default contentBackground.
	aScripter := BlScripter new element: aPane.
	anEditor := (aPane query // BrEditor) result last.
	aBorder := aTheme editor borderColor blocResolveColorForTheme: aTheme.
	aFocusedBorder := aTheme editor focusedBorderColor
			blocResolveColorForTheme: aTheme.
	aForeground := aTheme label metadataTextForeground
			blocResolveColorForTheme: aTheme.
	self
		assertLabels: {aPane editLabelText}
		foreground: aForeground
		in: aScripter.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The redirect count uses the editor border color';
				// BrEditor;
				@ [ :each | each == anEditor ];
				value: [ :each | each border paint color blocResolveColorForTheme: each theme ]
					equals: aBorder ].
	aScripter mouseMoveOver
		// BrEditor;
		@ [ :each | each == anEditor ];
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Hover keeps the editor border color';
				// BrEditor;
				@ [ :each | each == anEditor ];
				value: [ :each | each border paint color blocResolveColorForTheme: each theme ]
					equals: aBorder ].
	aScripter requestFocus
		// BrEditor;
		@ [ :each | each == anEditor ];
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Focus uses the focused editor border color';
				// BrEditor;
				@ [ :each | each == anEditor ];
				value: [ :each | each border paint color blocResolveColorForTheme: each theme ]
					equals: aFocusedBorder ].
	^ aScripter
]

{ #category : #'examples - debugger' }
GtThemeExamples >> debuggerStackNavigationWithTheme: aTheme [
	| aScripter labelForeground isReceiverLabel |
	aScripter := GtScripterDebuggerExamples new scripterOnALongMethod.
	aScripter root theme: aTheme.
	aScripter element theme: aTheme.
	aScripter pulse.
	labelForeground := [ :aLabel | 
		self
			resolvedTextForegroundOf: (aLabel children detect: [ :each | each isKindOf: BlAttributedTextElement ]) ].
	isReceiverLabel := [ :aLabel | aLabel text asString = 'a GtPharoDummyOneObject' ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Sidebar and stack index use the navigation background';
				// GtPharoStackElement;
				value: [ :aStack | 
						| aSidebar anIndex |
						aSidebar := (aStack query // GtPhlowHorizontalSidebarElement) result first.
						anIndex := aStack stackIndexList.
						{aSidebar contentElement background paint color
								blocResolveColorForTheme: aSidebar contentElement theme.
							anIndex background paint color blocResolveColorForTheme: anIndex theme} ]
					equals: {aTheme default navigationBackground rawColor.
							aTheme default navigationBackground rawColor} ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Stack column title uses the metadata foreground';
				// GtPharoStackElement;
				value: [ :aStack | 
						| aLabel |
						aLabel := (aStack stackIndexList query // BrLabel) result
								detect: [ :each | each text asString = 'Package' ].
						labelForeground value: aLabel ]
					equals: aTheme label metadataTextForeground rawColor ].
	aScripter click
		label: 'Open Receivers';
		// GtPharoStackElement;
		// BrTab;
		@ [ :aTab | aTab label asString = 'Receivers' ];
		play.
	aScripter wait
		forCondition: [ :aSpace | 
				(aSpace root query // GtPharoStackElement // BrGroupedList // BrLabel) result
					anySatisfy: isReceiverLabel ]
			pulseDuring: 3 seconds;
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The receiver header uses the metadata foreground';
				// GtPharoStackElement;
				// BrGroupedList;
				// BrLabel;
				@ isReceiverLabel;
				value: labelForeground equals: aTheme label metadataTextForeground rawColor ].
	^ aScripter
]

{ #category : #'examples - debugger' }
GtThemeExamples >> debuggerVariableErrorColorsWithTheme: aTheme [
	| aDebugger aRow aNode aScripter |
	aDebugger := GtPharoDebuggerElement new.
	aRow := aDebugger createVariableRowElement theme: aTheme.
	aNode := GtInspectorSlotNode
			hostObject: Object new
			slot: (GtPharoDummyOneObject slotNamed: #instA).
	aScripter := BlScripter new element: aRow.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Bind a variable whose slot cannot be read';
				block: [ :aRowElement | aDebugger updateRowElement: aRowElement withVariableNode: aNode ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The variable error uses the status error foreground';
				// #valueLabelId;
				value: [ :aLabel | 
						{aLabel text asString.
							self resolvedTextForegroundOf: aLabel children first} ]
					equals: {aNode errorMessage.
							aTheme status errorTextForeground blocResolveColorForTheme: aTheme} ].
	^ aScripter
]

{ #category : #debugger }
GtThemeExamples >> debuggingStackSignalTextPaintsWithTheme: aTheme [
	| aSignal aView aContainer aLabel aVariable aRemoteText aDefaultTheme aRemoteForeground |
	aSignal := GtDebuggerStackElementOnUpdateSessionSignal new.
	aView := aSignal gtDebuggingSessionStackFor: GtPhlowView empty.
	aContainer := (aView itemStencil value: nil)
			theme: aTheme;
			background: aTheme default contentBackground.
	aVariable := thisContext gtVariables
			detect: [ :each | each name asString = 'aTheme' ].
	aView itemDataBinder
		value: aContainer
		value: aVariable
		value: nil.
	aLabel := aContainer content.
	self
		assert: (self resolvedTextForegroundOf: aLabel)
		equals: (aTheme label metadataTextForeground blocResolveColorForTheme: aTheme).
	aDefaultTheme := BlTheme default.
	aRemoteText := aView itemText cull: aVariable cull: 1.
	aRemoteForeground := (aRemoteText attributesAt: 1)
			detect: [ :each | each isKindOf: BlTextForegroundAttribute ].
	self
		assert: aRemoteForeground asGtRemotePhlowTextAttribute color asColor
		equals: (aDefaultTheme label metadataTextForeground
				blocResolveColorForTheme: aDefaultTheme).
	^ aLabel
]

{ #category : #private }
GtThemeExamples >> editorCodeFontWithSize: aSize in: aTheme [
	^ (aTheme editor defaultCodeFont blocResolveFontForTheme: aTheme) copy
		fontSize: aSize;
		yourself
]

{ #category : #'examples - world' }
GtThemeExamples >> emptyWorldSpotterScripterWithTheme: aTheme [
	| aScripter |
	aScripter := GtWorldByScripterExamples new worldElementInScripter.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the World theme';
				block: [ :aWorld | aWorld theme: aTheme ] ].
	aScripter
		clickStep: [ :aStep | 
			aStep
				label: 'Open the World Spotter';
				// GtWorldSpotterSearchElementId ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> jobNotificationSummaryColorsWithTheme: aTheme switchingTo: anotherTheme [
	| aJob aNotification aFixture aScripter aBadge themes check |
	aJob := (GtJob block: [ :job |  ]) label: 'Pulling...'.
	aNotification := GtNotificationJob new
			summaryClass: GtSingleJobNotificationSummary;
			job: aJob.
	aFixture := GtNotificationBadgeByScripterExamples new.
	aScripter := aFixture scripter.
	aScripter extent: 420 @ 185.
	aScripter root theme: aTheme.
	aScripter element: BlElement new.
	aScripter space showNotification: aNotification.
	aScripter pulseUntilReady.
	aBadge := (aScripter root query // GtNotificationsBadgeElement) anyOne.
	themes := {aTheme.
			anotherTheme}.
	check := [ :aContainer :aLocalTheme | 
		aScripter root
			theme: aLocalTheme;
			background: aLocalTheme default contentBackground.
		aScripter pulseUntilReady.
		self assertJobSummaryColorsIn: aContainer theme: aLocalTheme ].
	self assert: aBadge isDropdownVisible not.
	themes do: [ :each | check value: aBadge badgeContainer value: each ].
	aFixture clickOnBadgeIn: aScripter do: [ :aStep |  ].
	self assert: aBadge isDropdownVisible.
	themes
		reverseDo: [ :each | check value: aBadge dropdownBadgeContainer value: each ].
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterAnnotationCodeFontsWithTheme: aTheme [
	| someTexts someButtons aCodeFont aScripter |
	someTexts := (#('{{gtFileReference:path=font-example.txt|label="File reference"}}' '{{gtObject:id=eehjmwhvkh4de3o55fyirb3fo|fallbackLabelString=''Object reference''}}')
			collect: [ :aSource | 
				| aSnippet aText |
				aSnippet := LeTextSnippet new string: aSource.
				aText := aSnippet text.
				(LeSnippetStyler new snippetViewModel: aSnippet asSnippetViewModel)
					style: aText
					ast: (LeParser parse: aSource).
				aText ])
			, {LeObjectReferenceAnnotationStylerExamples new styledTextWithObject.
					LePragmaAnnotationStylerExamples new textOfSnippetWithPragmaAnnotation.
					LeSymbolAnnotationStylerExamples new textOfSnippetWithSymbolAnnotation.
					LeWordAnnotationStylerExamples new textOfSnippetWithWordAnnotation}.
	someButtons := someTexts
			collect: [ :aText | 
				| anIndex anAttribute |
				anIndex := (1 to: aText size)
						detect: [ :i | (aText attributesAt: i) anySatisfy: [ :each | each class = GtButtonAttribute ] ]
						ifNone: [ self assert: false description: 'No annotation button for ' , aText asString ].
				anAttribute := (aText attributesAt: anIndex)
						detect: [ :each | each class = GtButtonAttribute ].
				anAttribute stencil asElement ].
	aCodeFont := self editorCodeFontWithSize: 20 in: aTheme.
	aTheme editor defaultCodeFont: aCodeFont.
	aScripter := BlScripter new
			element: (BrVerticalPane new
					fitContent;
					addChildren: someButtons;
					yourself).
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the theme with a larger code font';
				block: [ aScripter root
						theme: aTheme;
						background: aTheme default contentBackground ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Use the theme code font for all six annotation buttons';
				value: [ :aPane | 
						aPane children
							collect: [ :aButton | 
								| aLabel aStyle |
								aLabel := (aButton query // BlAttributedTextElement) anyOne.
								aStyle := self resolvedTextFontStyleOf: aLabel at: 1.
								{aStyle resolvedFontFamilyName.
									aStyle resolvedFontSize value} ] ]
					equals: (someButtons
							collect: [ :aButton | 
								{aCodeFont familyName.
									17} ]) ].
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterCreateExampleCodeFontWithTheme: aTheme [
	| aForm someFields aScripter aCodeFont |
	aForm := LePharoCreateExampleElement new.
	someFields := (aForm query // BrEditableLabel) result.
	self assert: someFields size equals: 3.
	someFields
		with: #('Object' 'example' 'Examples')
		do: [ :aField :aString | aField text: aString ].
	aCodeFont := self editorCodeFontWithSize: 20 in: aTheme.
	aTheme editor defaultCodeFont: aCodeFont.
	aScripter := BlScripter new element: aForm.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the theme with a larger code font';
				block: [ aScripter root
						theme: aTheme;
						background: aTheme default contentBackground ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Use the code font with the form’s 10 pt field size';
				do: [ someFields
						do: [ :aField | 
							| aParagraph aStyle |
							aParagraph := (aField query // BrTextEditorParagraphElement) anyOne.
							aStyle := self resolvedTextFontStyleOf: aParagraph at: 1.
							self assert: aStyle resolvedFontFamilyName equals: aCodeFont familyName.
							self assert: aStyle resolvedDefaultFontSize equals: 20.
							self assert: aStyle resolvedFontSize value equals: 10 ] ] ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> lepiterExampleRenderingForegroundWithTheme: aTheme [
	| aSnippet aSnippetElement aScripter |
	aSnippet := LeExampleSnippetViewModelExamples new instanceSideExampleSnippet.
	aSnippetElement := LeExampleSnippetElement new
			snippetViewModel: aSnippet asSnippetViewModel.
	aScripter := BlScripter new.
	aScripter space root theme: aTheme.
	aScripter element: aSnippetElement snippetContent.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the pending example snippet label foreground';
				// #example;
				// BlAttributedTextElement;
				@ [ :aGlyph | aGlyph text asString beginsWith: 'Rendering' ];
				value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
					equals: (aTheme label metadataTextForeground blocResolveColorForTheme: aTheme) ].
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterExportColorsWithTheme: aTheme [
	| resources log pane scripter |
	resources := LeExportResources new.
	{'Cover' -> (LeExportAssembledResourceState new duration: 4 seconds).
		'Figure' -> (LeExportAssembledResourceState new duration: 12 seconds).
		'Details' -> LeExportUninitializedResourceState default.
		'Diagram' -> (LeExportProblemResourceState new message: 'Missing preview')}
		do: [ :entry | 
			resources
				addResource: (LeExportSnippetResource new
						source: entry key;
						path: Path * 'assets' / (entry key asLowercase , '.png');
						state: entry value) ].
	log := LeExportLog new.
	log
		addItem: (LeExportUnsupportedSnippetLogItem new
				snippet: (LeTextSnippet string: 'Example preview')).
	pane := BrVerticalPane new
			matchParent;
			padding: (BlInsets all: 12);
			background: aTheme default contentBackground.
	(resources gtResourcesFor: GtPhlowView empty)
		asElementDo: [ :element | 
			pane
				addChild: (element
						constraintsDo: [ :constraints | 
							constraints horizontal matchParent.
							constraints vertical exact: 145 ]) ].
	(log gtLogItemsFor: GtPhlowView empty)
		asElementDo: [ :element | 
			pane
				addChild: (element
						constraintsDo: [ :constraints | 
							constraints horizontal matchParent.
							constraints vertical exact: 85 ]) ].
	pane addChild: resources durationHistogram asElement.
	scripter := BlScripter new.
	scripter root theme: aTheme.
	scripter
		extent: 680 @ 430;
		element: pane.
	{'ready (4s)' -> aTheme status successTextForeground.
		'uninitialized' -> aTheme status failureTextForeground.
		'problem' -> aTheme status errorTextForeground.
		'unsupported snippet' -> aTheme status errorTextForeground}
		do: [ :entry | 
			scripter
				checkStep: [ :step | 
					step
						label: 'Check the foreground of ' , entry key;
						// BlAttributedTextElement;
						@ [ :label | label text asString beginsWith: entry key ];
						value: [ :label | self resolvedTextForegroundOf: label ]
							equals: (entry value blocResolveColorForTheme: aTheme) ] ].
	scripter
		checkStep: [ :step | 
			step
				label: 'Check the duration histogram bar';
				// GtPlotterVerticalValueBarsElement;
				@ 1;
				value: [ :bars | 
						| bar |
						bar := bars children first.
						bar background paint color blocResolveColorForTheme: bar theme ]
					equals: (aTheme status activityBackgroundColor
							blocResolveColorForTheme: aTheme) ].
	^ scripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterLinkHoverColorsWithTheme: aTheme [
	| aPane aScripter |
	aPane := BrVerticalPane new
			matchParent;
			padding: (BlInsets all: 12);
			theme: aTheme;
			background: aTheme default contentBackground.
	aPane
		addChild: ((LeSnippetStylerVisitor
				textLinkButtonPadding: BlInsets empty
				margin: BlInsets empty
				valid: true) label: 'Valid link');
		addChild: ((LeSnippetStylerVisitor
				textLinkButtonPadding: BlInsets empty
				margin: BlInsets empty
				valid: false) label: 'Broken link').
	aScripter := BlScripter new.
	aScripter extent: 180 @ 90.
	aScripter element: aPane.
	self
		assertLepiterLinkHover: 'Valid link'
		defaultPaint: aTheme link color
		hoveredPaint: aTheme link hoveredColor
		in: aScripter.
	self
		assertLepiterLinkHover: 'Broken link'
		defaultPaint: aTheme link errorColor
		hoveredPaint: aTheme link hoveredErrorColor
		in: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterPageLinkColorsWithTheme: aTheme [
	| aDatabase aSnippet aTargetPage aViewModel aStyler aSnippetElement aScripter |
	aDatabase := LeIncomingReferencesForUIExamples new
			databaseWithLinkedReferencesAmongPages.
	aSnippet := (aDatabase pageNamed: 'one') children second.
	aTargetPage := aDatabase pageNamed: 'three'.
	aViewModel := aSnippet asSnippetViewModel.
	aStyler := aViewModel coderViewModel addOnsFuture wait stylers
			detect: [ :each | each isKindOf: LeTextCoderStyler ].
	aStyler
		lepiterStyler: (LeReferenceStyler new
				snippetViewModel: aViewModel;
				referencedPage: aTargetPage).
	aSnippetElement := (aViewModel snippetView needsEmbellishments: false)
			asElement.
	aSnippetElement
		snippetViewModel: aViewModel;
		background: aTheme default contentBackground.
	aScripter := BlScripter new.
	aScripter root theme: aTheme.
	aScripter
		extent: 540 @ 380;
		element: aSnippetElement.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the referenced page link highlight';
				// BrButton;
				@ [ :aButton | aButton label asString = aTargetPage title ];
				value: [ :aButton | aButton background paint color blocResolveColorForTheme: aButton theme ]
					equals: ((aTheme button textHighlightColor blocResolveColorForTheme: aTheme) alpha: 0.5) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the highlighted link label foreground';
				// BrButton;
				@ [ :aButton | aButton label asString = aTargetPage title ];
				// #label;
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
					equals: (aTheme button defaultTextColor blocResolveColorForTheme: aTheme) ].
	aScripter
		clickStep: [ :aStep | 
			aStep
				label: 'Expand the referenced page inline';
				// BrInlineExpanderElement ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the expanded page background';
				// LePageToolContentTreeElement;
				value: [ :aPageContent | 
						| aPreview |
						aPreview := aPageContent parent.
						aPreview background paint color blocResolveColorForTheme: aPreview theme ]
					equals: (aTheme default contentBackground blocResolveColorForTheme: aTheme) ].
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterRegisterDatabaseTextFontWithTheme: aTheme [
	| aDropdown aScripter aTextFont |
	aDropdown := LeRegisterDbDropdown directory: FileSystem memory root.
	aTextFont := (aTheme editor defaultTextFont blocResolveFontForTheme: aTheme)
			copy
			fontSize: 20;
			yourself.
	aTheme editor defaultTextFont: aTextFont.
	aScripter := BlScripter new element: aDropdown dropdownContent.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the theme with a larger regular font';
				block: [ aScripter root
						theme: aTheme;
						background: aTheme default contentBackground ] ].
	#('Register this Lepiter database?' 'Name:' 'Directory:' 'Page count:')
		do: [ :aPrefix | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Use the regular font for ' , aPrefix;
						// BrTextEditorParagraphElement;
						@ [ :aParagraph | aParagraph text asString beginsWith: aPrefix ];
						value: [ :aParagraph | 
								| aStyle |
								aStyle := self resolvedTextFontStyleOf: aParagraph at: 1.
								{aStyle resolvedFontFamilyName.
									aStyle resolvedDefaultFontSize.
									aStyle resolvedFontSize value} ]
							equals: {aTextFont familyName.
									20.
									14} ] ].
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterSearchAndToolsLinkStatusesWithTheme: aTheme [
	| aDatabase anOrigin aView anElement aScripter |
	aDatabase := LeExplicitlyAttachedLinksExamples new
			databaseWithExplicitLinkBetweenPages.
	anOrigin := aDatabase pageNamed: 'Page 1'.
	aDatabase
		addExplicitLink: (LeAttachedLink new
				originReference: (LeLinkPageUidReference forPageUid: anOrigin uid);
				targetReference: (LeLinkPageUidReference forPageUid: aDatabase newUID)).
	aDatabase
		addExplicitLink: (LeAttachedLink new
				originReference: (LeLinkPageUidReference forPageUid: anOrigin uid);
				targetReference: (LeLinkExternalUrlReference forUrl: 'https://example.invalid/')).
	aView := aDatabase explicitLinks gtViewExplicitLinksFor: GtPhlowView empty.
	anElement := aView asElementDo: [ :each | each ].
	aScripter := BlScripter new.
	aScripter extent: 620 @ 210.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter element: anElement.
	{'exists' -> aTheme status successTextForeground.
		'not found' -> aTheme status errorTextForeground.
		'indecisive' -> aTheme label metadataTextForeground}
		do: [ :anExpected | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the link status ' , anExpected key;
						// BlTextElement;
						@ [ :aGlyph | aGlyph text asString = anExpected key ];
						value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
							equals: (anExpected value blocResolveColorForTheme: aTheme) ] ].
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterSearchAndToolsPageComparisonWithTheme: aTheme [
	| anExistingDatabase anIncomingDatabase anExistingPage anIncomingPage aComparison aScripter |
	anExistingDatabase := LeDatabase new.
	anIncomingDatabase := LeDatabase new.
	anExistingPage := LePage named: 'Project notes'.
	anIncomingPage := LePage named: 'Revised project notes'.
	anExistingDatabase addPage: anExistingPage.
	anIncomingDatabase addPage: anIncomingPage.
	anExistingPage addSnippet: (LeTextSnippet new string: 'Original notes').
	anIncomingPage addSnippet: (LeTextSnippet new string: 'Updated notes').
	aComparison := LeDuplicatePageIdError new
			pageInCurrentDatabase: anExistingPage;
			pageToAdd: anIncomingPage;
			createAnnotatedPagesElement.
	aScripter := BlScripter new.
	aScripter extent: 680 @ 310.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter element: aComparison.
	#('Existing page' 'New page')
		do: [ :aTitle | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the ' , aTitle , ' label';
						// BlTextElement;
						@ [ :aGlyph | aGlyph text asString = aTitle ];
						value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
							equals: (aTheme label defaultTextForeground blocResolveColorForTheme: aTheme) ] ].
	1
		to: 2
		do: [ :anIndex | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the page comparison border';
						// LePageToolContentTreeElement;
						@ anIndex;
						value: [ :aPreview | aPreview border paint color blocResolveColorForTheme: aPreview theme ]
							equals: (aTheme default subtleBorderColor blocResolveColorForTheme: aTheme) ] ].
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterSearchAndToolsResultsWithTheme: aTheme [
	| aDatabase aPage aSnippet anItemType anItem aScripter |
	aDatabase := LeDatabase new.
	aPage := LePage named: 'Searching Lepiter'.
	aDatabase addPage: aPage.
	aSnippet := LeTextSnippet new string: 'Read the highlighted search result.'.
	aPage addSnippet: aSnippet.
	anItemType := GtSearchSnippetItemType new.
	anItem := anItemType createElement.
	anItemType
		bindElement: anItem
		toEntity: aSnippet
		fromFilter: (LeSearchSubstringSnippetFilter substring: 'highlighted').
	aScripter := BlScripter new.
	aScripter extent: 460 @ 140.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter element: anItem.
	aScripter pulseUntilReady.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the matched text underline';
				// LeCollapsedSummarySnippetElement;
				// BlTextElement;
				value: [ :aGlyph | 
						| anIndex anAttribute aTextStyle |
						anIndex := aGlyph text asString findString: 'highlighted'.
						anAttribute := (aGlyph text attributesAt: anIndex)
								detect: [ :each | each isKindOf: BlTextDecorationAttribute ].
						aTextStyle := BlTextFontAndStyleBuilder new.
						anAttribute applyOnFontAndStyleBuilder: aTextStyle theme: aGlyph theme.
						{aTextStyle decoration color.
							aTextStyle decoration thickness} ]
					equals: {aTheme editor sourceReferenceHighlight
								blocResolveColorForTheme: aTheme.
							3} ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the search result page title';
				// LeSnippetHeaderElement;
				// BlTextElement;
				@ [ :aGlyph | aGlyph text asString = aPage title ];
				value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
					equals: (aTheme button defaultTextForeground blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the search result snippet type';
				// LeSnippetHeaderElement;
				// BlTextElement;
				@ [ :aGlyph | aGlyph text asString = aSnippet class description ];
				value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
					equals: (aTheme label metadataTextForeground blocResolveColorForTheme: aTheme) ].
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterSnippetAndPageExampleColorsWithTheme: aTheme [
	| aSnippet aSnippetElement aPane aScripter |
	aSnippet := LeExampleSnippet new
			exampleBehaviorName: 'LeMissingThemeExample';
			exampleSelector: #example;
			previewHeight: 70.
	aSnippetElement := LeExampleSnippetElement new
			layout: BlLinearLayout vertical;
			hMatchParent;
			vFitContent;
			snippetViewModel: aSnippet asSnippetViewModel.
	aSnippetElement
		addChildren: {aSnippetElement snippetToolbar.
				aSnippetElement snippetContent}.
	aPane := BrVerticalPane new
			matchParent;
			padding: (BlInsets all: 10);
			theme: aTheme;
			background: aTheme default contentBackground;
			addChild: aSnippetElement.
	aScripter := BlScripter new.
	aScripter extent: 620 @ 140.
	aScripter space root theme: aTheme.
	aScripter element: aPane.
	aScripter check
		label: 'The example annotation delimiter uses markup foreground';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = '{{gtExample:' ];
		value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
			equals: (aTheme markup foreground blocResolveColorForTheme: aTheme);
		play.
	aScripter wait
		forCondition: [ :aSpace | 
				(aSpace root query // BrLabel) result
					anySatisfy: [ :aLabel | aLabel text asString = 'Example not found' ] ]
			pulseDuring: 3 seconds;
		play.
	aScripter check
		label: 'The missing example preview uses the metadata foreground';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = 'Example not found' ];
		value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
			equals: (aTheme label metadataTextForeground blocResolveColorForTheme: aTheme);
		play.
	aScripter check
		label: 'The example editor uses the theme for syntax and background';
		// GtSourceCoderEditorId;
		value: [ :anEditor | 
				{self resolvedTextForegroundOf: anEditor.
					anEditor background paint color blocResolveColorForTheme: anEditor theme} ]
			equals: {aTheme editor pharoDeclaredVariableForeground
						blocResolveColorForTheme: aTheme.
					aTheme default contentBackground blocResolveColorForTheme: aTheme};
		play.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterSnippetAndPageHoverColorsWithTheme: aTheme [
	| aCard aPage aPane aScripter |
	aCard := LeIncomingPageLinkCardElementExamples new
			pageReferencedParagraphCardElement.
	aPage := aCard incomingPageLinkCardViewModel referencedPage.
	aPane := BrVerticalPane new
			matchParent;
			padding: (BlInsets all: 12);
			cellSpacing: 10;
			theme: aTheme;
			background: aTheme default navigationBackground.
	aPane
		addChild: ((LePageTitleLabelBuilder forPage: aPage) build id: #existingPageLabel);
		addChild: ((LePageTitleLabelBuilder forTitle: 'Missing page' andDatabase: aPage database)
				build id: #missingPageLabel);
		addChild: aCard.
	aScripter := BlScripter new.
	aScripter extent: 440 @ 260.
	aScripter space root theme: aTheme.
	aScripter element: aPane.
	aScripter mouseMoveOver
		label: 'Hover the incoming link card';
		// LeIncomingPageLinkCardElement;
		play.
	aScripter check
		label: 'The incoming link card uses the content fill and hovered border';
		// LeIncomingPageLinkCardElement;
		value: [ :aLinkCard | 
				{aLinkCard background paint color blocResolveColorForTheme: aLinkCard theme.
					aLinkCard border paint color blocResolveColorForTheme: aLinkCard theme} ]
			equals: {aTheme default contentBackground blocResolveColorForTheme: aTheme.
					aTheme button hoveredBorderColor blocResolveColorForTheme: aTheme};
		play.
	aScripter mouseMoveOver
		label: 'Hover the existing page label';
		id: #existingPageLabel;
		play.
	aScripter check
		label: 'The existing page label uses the item hover fill';
		id: #existingPageLabel;
		value: [ :aLabel | aLabel background paint color blocResolveColorForTheme: aLabel theme ]
			equals: (aTheme item hoveredColor blocResolveColorForTheme: aTheme);
		play.
	aScripter mouseMoveOver
		label: 'Hover the missing page label';
		id: #missingPageLabel;
		play.
	aScripter check
		label: 'The missing page label uses the pale error fill';
		id: #missingPageLabel;
		value: [ :aLabel | aLabel background paint color blocResolveColorForTheme: aLabel theme ]
			equals: (aTheme status paleErrorBackgroundColor blocResolveColorForTheme: aTheme);
		play.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterSnippetToolsColorsWithTheme: aTheme [
	| aForm aRewriteSnippet aRewriteElement aComment aPane aScripter |
	aForm := LePharoCreateExampleElement new.
	(aForm query // BrEditableLabel) result
		with: #('Object' 'example' 'Examples')
		do: [ :aField :aString | aField text: aString ].
	aRewriteSnippet := LeSmaCCRewriteSnippetExamples new
			startingStateIsKeptWhenTheParserIsSetAgain.
	aRewriteSnippet
		search: 'return 1;';
		replace: 'return 2;'.
	aRewriteElement := LeSmaCCRewriteSnippetElement new
			snippetViewModel: aRewriteSnippet asSnippetViewModel.
	aComment := LeCommentSnippetElement new
			snippetViewModel: (LeCommentSnippet new string: 'An editorial note') asSnippetViewModel.
	aPane := BrVerticalPane new
			size: 720 @ 440;
			padding: (BlInsets all: 12);
			cellSpacing: 12;
			background: aTheme default contentBackground;
			addChild: aForm;
			addChild: aRewriteElement snippetContent;
			addChild: aComment snippetContent.
	aScripter := BlScripter new extent: 720 @ 440.
	aScripter space root theme: aTheme.
	aScripter element: aPane.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the editable example field foreground';
				// BrEditableLabel;
				@ 1;
				value: [ :anEditor | anEditor aptitude defaultForeground blocResolveColorForTheme: anEditor theme ]
					equals: (aTheme label defaultTextForeground blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the rewrite parser dropdown background';
				// BrButton;
				@ [ :aButton | aButton label asString = 'JavaParser' ];
				value: [ :aButton | aButton background paint color blocResolveColorForTheme: aButton theme ]
					equals: (aTheme status neutralBackgroundColor blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the rewrite parser label foreground';
				// BrButton;
				@ [ :aButton | aButton label asString = 'JavaParser' ];
				// BlAttributedTextElement;
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
					equals: (aTheme label defaultTextForeground blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the comment editor background';
				value: [ | anEditor |
						anEditor := aComment editorElement.
						anEditor background paint color blocResolveColorForTheme: anEditor theme ]
					equals: (aTheme default newsBackgroundColor
							blocResolveColorForTheme: aTheme) ].
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterTextSnippetColorsWithTheme: aTheme [
	| aScripter aLinkColor aMarkupColor |
	aLinkColor := aTheme link color blocResolveColorForTheme: aTheme.
	aMarkupColor := aTheme markup foreground blocResolveColorForTheme: aTheme.
	aScripter := LeTextSnippetByScripterExamples new
			backspaceKeypressAfterAnnotation_fluentAPI_brickEditor.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the theme to the Lepiter page';
				block: [ :aPageElement | 
					aPageElement theme: aTheme.
					aScripter space root
						theme: aTheme;
						background: aTheme default contentBackground ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the focused text snippet background';
				// LeTextCoderSnippetElement;
				// #snippetContainer;
				value: [ :aContainer | aContainer background paint color blocResolveColorForTheme: aContainer theme ]
					equals: (aTheme default contentBackground blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the regular text foreground';
				// LeTextCoderSnippetElement;
				// BrTextEditorParagraphElement;
				value: [ :aParagraph | 
						| aStyle |
						aStyle := BlTextFontAndStyleBuilder new.
						(aParagraph text attributesAt: 1)
							do: [ :anAttribute | anAttribute applyOnFontAndStyleBuilder: aStyle theme: aParagraph theme ].
						aStyle hasCustomColor
							ifTrue: [ aStyle color ]
							ifFalse: [ aParagraph defaultTextColor blocResolveColorForTheme: aParagraph theme ] ]
					equals: (aTheme editor defaultTextForeground
							blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the external link foreground';
				// LeTextCoderSnippetElement;
				// BlTextElement;
				@ [ :aLabel | aLabel text asString = 'gtoolkit.com' ];
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
					equals: aLinkColor ].

	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the annotation and link markup foreground';
				// LeTextCoderSnippetElement;
				// GtSourceCoderEditorInnerId;
				value: [ :anEditor | 
						| aText |
						aText := anEditor text.
						#('Object' 'gtoolkit.com')
							collect: [ :aString | 
								| anAttribute anIndex |
								anIndex := aText asString findString: aString.
								anAttribute := (aText attributesAt: anIndex)
										detect: [ :each | each isKindOf: BlTextForegroundAttribute ].
								anAttribute paint blocResolveColorForTheme: anEditor theme ] ]
					equals: {aMarkupColor.
							aMarkupColor} ].
	self
		assertLepiterLinkHover: 'Object'
		defaultPaint: aTheme link color
		hoveredPaint: aTheme link hoveredColor
		in: aScripter.
	^ aScripter
]

{ #category : #'examples - lepiter' }
GtThemeExamples >> lepiterTextSnippetFontsWithTheme: aTheme [
	| aScripter aTextFont aCodeFont resolveFont |
	aTextFont := (aTheme editor defaultTextFont blocResolveFontForTheme: aTheme)
			copy
			fontSize: 19;
			yourself.
	aCodeFont := self editorCodeFontWithSize: 20 in: aTheme.
	aTheme editor
		defaultTextFont: aTextFont;
		defaultCodeFont: aCodeFont.
	resolveFont := [ :anElement | 
		| aStyle |
		aStyle := self resolvedTextFontStyleOf: anElement at: 1.
		{aStyle resolvedFontFamilyName.
			aStyle resolvedFontSize value} ].
	aScripter := LeTextSnippetByScripterExamples new
			backspaceKeypressAfterAnnotation_fluentAPI_brickEditor.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the theme with custom text and code fonts';
				block: [ :aPageElement | 
					aPageElement theme: aTheme.
					aScripter space root
						theme: aTheme;
						background: aTheme default contentBackground ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Regular snippet text uses the theme text font';
				// LeTextCoderSnippetElement;
				// BrTextEditorParagraphElement;
				value: resolveFont
					equals: {aTextFont familyName.
							aTextFont fontSize value} ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The annotation label uses the theme code font';
				// LeTextCoderSnippetElement;
				// BlAttributedTextElement;
				@ [ :aLabel | aLabel text asString = 'Object' ];
				value: resolveFont
					equals: {aCodeFont familyName.
							aCodeFont fontSize value} ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The external link preview uses the theme text font';
				// LeTextCoderSnippetElement;
				// BlTextElement;
				@ [ :aLabel | aLabel text asString = 'gtoolkit.com' ];
				value: resolveFont
					equals: {aTextFont familyName.
							aTextFont fontSize value} ].
	^ aScripter
]

{ #category : #magritte }
GtThemeExamples >> magritteActionColorsWithTheme: aTheme [
	| aScripter |
	aScripter := GtMagritteByScripterExamples new
			addressWithCallbacksAndDefectiveAcceptAction.
	aScripter extent: 850 @ 215.
	aScripter element theme: aTheme.
	aScripter space root
		size: aScripter extent;
		theme: aTheme;
		background: aTheme default contentBackground.

	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The execution error uses the status background';
				// GtMagritteExecutionStatusElementId;
				value: [ :aStatus | 
						aStatus background isTransparent
							ifTrue: [ Color transparent ]
							ifFalse: [ aStatus background paint color blocResolveColorForTheme: aStatus theme ] ]
					equals: aTheme status errorBackgroundColor rawColor ];
		checkStep: [ :aStep | 
			aStep
				label: 'The exception text uses the regular foreground';
				// GtMagritteExecutionStatusElementId;
				// BrLabel;
				/ #label;
				value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
					equals: aTheme label defaultTextForeground rawColor ];
		checkStep: [ :aStep | 
			aStep
				label: 'The debugger icon uses the button foreground';
				// GtMagritteExecutionStatusElementId;
				// BrButton;
				/ #icon;
				value: [ :anIcon | anIcon background paint color blocResolveColorForTheme: anIcon theme ]
					equals: aTheme button defaultTextForeground rawColor ].

	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Show the executing state';
				// GtMagritteExecutionStatusElementId;
				block: [ :aStatus | aStatus onExecutionStatusChanged: GtMagritteExecutionExecutingStatus new ] ];
		checkStep: [ :aStep | 
			aStep
				label: 'The executing state uses the metadata foreground';
				// GtMagritteExecutionStatusElementId;
				// BrLabel;
				/ #label;
				value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
					equals: aTheme label metadataTextForeground rawColor ];
		checkStep: [ :aStep | 
			aStep
				label: 'The executing state clears the error background';
				// GtMagritteExecutionStatusElementId;
				value: [ :aStatus | aStatus background isTransparent ] equals: true ].

	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Show the failed action again';
				// GtMagritteExecutionStatusElementId;
				block: [ :aStatus | 
					aStatus
						onExecutionStatusChanged: aStatus mementoViewModel memento executionStatus valueOrNil ] ].

	^ aScripter
]

{ #category : #magritte }
GtThemeExamples >> magritteReadOnlyEditorColorsWithTheme: aTheme [
	| aScripter aPortId anActionId |
	aScripter := GtMagritteByScripterExamples new serverObjectInStartedState.
	aScripter extent: 520 @ 210.
	aScripter element theme: aTheme.
	aScripter space root
		size: aScripter extent;
		theme: aTheme;
		background: aTheme default contentBackground.
	aPortId := GtMagritteFieldElementId new
			description: aScripter model portDescription.
	anActionId := GtMagritteActionElementId new
			description: aScripter model startAndStopActionDescription.

	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the Magritte editor aptitude to the read-only port';
				// aPortId;
				block: [ :anEditor | anEditor addAptitude: GtMagritteEditorAptitude new ] ].
	aScripter mouseMoveOver
		// aPortId;
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The hovered read-only editor uses the disabled surface';
				// aPortId;
				value: [ :anEditor | anEditor background paint color blocResolveColorForTheme: anEditor theme ]
					equals: aTheme button disabledBackgroundColor rawColor ].

	aScripter requestFocus
		// aPortId;
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The focused read-only editor uses the focus color';
				// aPortId;
				value: [ :anEditor | anEditor background paint color blocResolveColorForTheme: anEditor theme ]
					equals: aTheme editor focusedBorderColor rawColor ];
		checkStep: [ :aStep | 
			aStep
				label: 'The focused read-only text contrasts with its background';
				// aPortId;
				// BrTextElementWithCursors;
				value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
					equals: aTheme editor focusedReadOnlyTextForeground rawColor ].

	aScripter requestFocus
		// anActionId;
		play.
	aScripter mouseMoveOver
		// anActionId;
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The read-only editor restores the normal foreground when focus moves';
				// aPortId;
				// BrTextElementWithCursors;
				value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
					equals: aTheme editor defaultTextForeground rawColor ].

	^ aScripter
]

{ #category : #magritte }
GtThemeExamples >> magritteValidationColorsWithTheme: aTheme [
	| aScripter aDescription aValidatorId |
	aScripter := GtMagritteByScripterExamples new addressEmptyStreet.
	aScripter extent: 520 @ 210.
	aScripter element theme: aTheme.
	aScripter space root
		size: aScripter extent;
		theme: aTheme;
		background: aTheme default contentBackground.
	aDescription := aScripter model descriptionStreet.
	aValidatorId := GtMagritteValidatorElementId new description: aDescription.

	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The field label uses the metadata foreground';
				// (GtMagritteFieldLabelId new description: aDescription);
				// #label;
				value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
					equals: aTheme label metadataTextForeground rawColor ];
		checkStep: [ :aStep | 
			aStep
				label: 'The changed field shows the change color';
				// aValidatorId;
				// GtMagritteChangeIndicatorId;
				value: [ :anElement | anElement isVisible ] equals: true;
				value: [ :anElement | anElement background paint color blocResolveColorForTheme: anElement theme ]
					equals: aTheme status changesBackgroundColor rawColor ];
		checkStep: [ :aStep | 
			aStep
				label: 'The invalid field shows the error color';
				// aValidatorId;
				// GtMagritteChangeErrorIndicatorId;
				value: [ :anElement | anElement isVisible ] equals: true;
				value: [ :anElement | anElement background paint color blocResolveColorForTheme: anElement theme ]
					equals: aTheme status errorBackgroundColor rawColor ];
		checkStep: [ :aStep | 
			aStep
				label: 'The validation message uses the error foreground';
				// aValidatorId;
				// GtMagritteIssuesExplanationId;
				value: [ :anEditor | anEditor isVisible ] equals: true;
				value: [ :anEditor | 
						| someGlyphs |
						someGlyphs := anEditor
								allChildrenBreadthFirstSelect: [ :each | each isKindOf: BrTextElementWithCursors ].
						(someGlyphs collect: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ])
							asSet ]
					equals: (Set with: aTheme status errorTextForeground rawColor) ];
		checkStep: [ :aStep | 
			aStep
				label: 'The Primary checkbox uses the control background';
				// (GtMagritteFieldElementId new description: aScripter model descriptionIsPrimary);
				// BrCheckbox;
				value: [ :aCheckbox | aCheckbox background paint color blocResolveColorForTheme: aCheckbox theme ]
					equals: aTheme button defaultBackground rawColor ].

	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> messageCodeFontsWithTheme: aTheme [
	| aCodeFont source aText resolveFont anEditor aScripter |
	aCodeFont := (self editorCodeFontWithSize: 20 in: aTheme)
			familyName: 'Inter';
			yourself.
	aTheme editor defaultCodeFont: aCodeFont.
	source := String lf
			join: #('`Point` {{gtExample:GtLMessageStylerExamples>>exampleAnnotationValue|label=#printString}}' '' '```text' 'Fenced example' '```' '' '| Column heading |' '| --- |' '| Cell |' '' '{{gtFileReference:path=font-example.txt}}').
	aText := GtLMessageStyler new privateStyle: source asRopedText.
	resolveFont := [ :aStyledText :anIndex :anEffectiveTheme | 
		| aStyle |
		aStyle := BlTextFontAndStyleBuilder new.
		(aStyledText attributesAt: anIndex)
			do: [ :anAttribute | anAttribute applyOnFontAndStyleBuilder: aStyle theme: anEffectiveTheme ].
		{aStyle resolvedFontFamilyName.
			aStyle resolvedFontSize value} ].
	#('Fenced example' 'Column heading' 'font-example.txt')
		do: [ :aMarker | 
			self
				assert: (resolveFont
						value: aText
						value: (source indexOfSubCollection: aMarker)
						value: aTheme)
				equals: {aCodeFont familyName.
						20} ].
	anEditor := BrEditor new
			aptitude: BrGlamorousRegularEditorAptitude;
			beReadOnlyWithSelection;
			hExact: 800;
			vFitContent;
			theme: aTheme;
			text: aText.
	aScripter := BlScripter new element: anEditor.
	#('Point' '(3@4)')
		do: [ :aLabel | 
			aScripter wait
				forElementCondition: [ :anElement | 
						(anElement query // BrButton) all
							anySatisfy: [ :aButton | aButton label asString = aLabel and: [ aButton isEnabled ] ] ]
					timeout: 5 seconds;
				play.
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Use the editor theme code font for button ' , aLabel;
						// BrButton;
						@ [ :aButton | aButton label asString = aLabel ];
						// #label;
						value: [ :aLabelElement | 
								resolveFont
									value: aLabelElement text
									value: 1
									value: aLabelElement theme ]
							equals: {aCodeFont familyName.
									20} ] ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> messageExampleErrorLinkColorsWithTheme: aTheme [
	| source text annotation styler attribute button pane scripter |
	source := '{{gtExample:GtLMessageStylerExamples>>exampleAnnotationValue|label=#printString}}'.
	text := source asRopedText.
	styler := GtLMessageStyler new.
	styler style: text.
	text
		clearAttributes: 1
		to: text size
		if: [ :each | true ].
	(LeParser parseWithErrors: source)
		withAllNodesDo: [ :node | (node isKindOf: LeExampleAnnotationNode) ifTrue: [ annotation := node ] ].
	styler
		styleButton: annotation
		forValuable: [ Error signal: 'Example result unavailable' ]
		defaultLabel: #printString
		withTool: [ self error: 'An error link should inspect the error' ].
	attribute := (text attributesAt: 1)
			detect: [ :each | each isKindOf: GtButtonAttribute ].
	button := attribute stencil build.
	pane := BrVerticalPane new
			theme: aTheme;
			hExact: 400;
			vFitContent;
			addChild: button;
			yourself.
	scripter := BlScripter new element: pane.
	scripter wait
		// BrButton;
		forElementCondition: [ :element | 
				element isEnabled
					and: [ element label asString includesSubstring: 'Example result unavailable' ] ]
			timeout: 5 seconds;
		play.
	self
		assertLink: 'Example result unavailable'
		defaultPaint: aTheme link errorColor
		hoveredPaint: aTheme link hoveredErrorColor
		hasIcon: false
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtThemeExamples >> messageLinkColorsWithTheme: aTheme [
	| editor source scripter |
	source := '[External link](https://example.com) [Missing file](file://someUnknownFile' , ') `Point`'.
	editor := BrEditor new
			aptitude: BrGlamorousRegularEditorAptitude;
			beReadOnlyWithSelection;
			hExact: 800;
			vFitContent;
			theme: aTheme;
			background: aTheme default contentBackground;
			text: (GtLMessageStyler new privateStyle: source asRopedText).
	scripter := BlScripter new element: editor.
	self
		assertLink: 'External link'
		defaultPaint: aTheme link color
		hoveredPaint: aTheme link hoveredColor
		hasIcon: true
		in: scripter.
	self
		assertLink: 'Missing file'
		defaultPaint: aTheme link errorColor
		hoveredPaint: aTheme link hoveredErrorColor
		hasIcon: true
		in: scripter.
	self
		assertLink: 'Point'
		defaultPaint: aTheme link color
		hoveredPaint: aTheme link hoveredColor
		hasIcon: false
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtThemeExamples >> messageMarkupUnderlaysWithTheme: aTheme [
	| source aText |
	source := '`1 + 2`' , String lf , String lf , '```text' , String lf
			, 'some text' , String lf , '```'.
	aText := GtLMessageStyler new privateStyle: source asRopedText.
	#('1 + 2' 'some text')
		do: [ :aCode | 
			| anUnderlay aStyleBuilder |
			anUnderlay := (aText attributesAt: (source indexOfSubCollection: aCode))
					detect: [ :each | each isKindOf: BlTextUnderlayAttribute ].
			aStyleBuilder := BlTextFontAndStyleBuilder new.
			anUnderlay applyOnFontAndStyleBuilder: aStyleBuilder theme: aTheme.
			self
				assert: aStyleBuilder background
				equals: aTheme markup background rawColor ].
	^ aText
]

{ #category : #examples }
GtThemeExamples >> messageSymbolButtonCodeFontWithTheme: aTheme [
	| aCodeFont anEditor aScripter |
	aCodeFont := (self editorCodeFontWithSize: 20 in: aTheme)
			familyName: 'Inter';
			yourself.
	aTheme editor defaultCodeFont: aCodeFont.
	anEditor := BrEditor new
			aptitude: BrGlamorousRegularEditorAptitude;
			beReadOnlyWithSelection;
			hExact: 400;
			vFitContent;
			theme: aTheme;
			text: GtLMessageStylerExamples new gtSymbolStyling.
	aScripter := BlScripter new element: anEditor.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Use the editor theme code font for the symbol label';
				// BrButton;
				// #label;
				value: [ :aLabel | 
						| aStyle |
						aStyle := self resolvedTextFontStyleOf: aLabel at: 1.
						{aStyle resolvedFontFamilyName.
							aStyle resolvedFontSize value} ]
					equals: {aCodeFont familyName.
							20} ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderClassExpanderBackgroundWithTheme: aTheme [
	| aCoder aPane aScripter |
	aCoder := GtPharoMethodCoder
			forClass: self class
			source: 'example ^ OrderedCollection new'.
	aPane := BrVerticalPane new
			matchParent;
			theme: aTheme;
			background: aTheme default contentBackground;
			addChild: aCoder asExpandedOnlyElement;
			yourself.
	aScripter := BlScripter new
			extent: 710 @ 530;
			element: aPane.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter
		clickStep: [ :aStep | 
			aStep
				label: 'Expand OrderedCollection';
				// (GtPharoBehaviorExpanderId indexed: 1) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The embedded class coder uses the theme content background';
				// GtCoderElement;
				value: [ :aClassCoder | aClassCoder background paint color blocResolveColorForTheme: aClassCoder theme ]
					equals: aTheme default contentBackground rawColor ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderCompletionColorsWithTheme: aTheme [
	| aScripter |
	aScripter := GtPharoMethodCoderByScripterExamples new
			emptyBodyMethodCoderUI_ModifySourceCode.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the theme to the coder';
				block: [ :aCoder | 
					aCoder
						theme: aTheme;
						background: aTheme default contentBackground ] ].
	aScripter
		assertStep: [ :aStep | 
			aStep
				label: 'Completion popup follows the editor theme';
				onSpaceRoot;
				// GtCompletionPopupElement;
				value: [ :aPopup | aPopup theme ] equals: aTheme;
				value: [ :aPopup | aPopup background paint color blocResolveColorForTheme: aPopup theme ]
					equals: aTheme default contentBackground rawColor ].
	aScripter
		assertStep: [ :aStep | 
			aStep
				label: 'Advice highlights use the theme error background';
				id: GtSourceCoderEditorId;
				id: GtSourceCoderEditorInnerId;
				value: [ :anEditor | 
						| aText aHighlight aStyleBuilder |
						aText := anEditor editor text.
						aHighlight := (aText attributesAt: aText size)
								detect: [ :anAttribute | anAttribute isKindOf: BlTextHighlightAttribute ].
						aStyleBuilder := BlTextFontAndStyleBuilder new.
						aHighlight applyOnFontAndStyleBuilder: aStyleBuilder theme: anEditor theme.
						aStyleBuilder background ]
					equals: aTheme status paleErrorBackgroundColor rawColor ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderDefineClassPreviewBackgroundWithTheme: aTheme [
	| aScripter |
	aScripter := GtPharoMethodCoderByScripterExamples new
			fixitCreateClass_03_click_define_class.
	aScripter element
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter extent: 670 @ 415.
	aScripter pulse.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The class definition preview uses the theme content background';
				// GtCreationFormWidget;
				value: [ :aForm | 
						{aForm theme.
							aForm background paint color blocResolveColorForTheme: aForm theme} ]
					equals: {aTheme.
							aTheme default contentBackground rawColor} ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The undefined class uses the pale error background';
				id: GtSourceCoderEditorId;
				value: [ :anEditor | 
						| aText anUnderlay aStyle |
						aText := anEditor text.
						anUnderlay := (aText
								attributesAt: (aText asString findString: 'ClassThatDoesNotExist'))
								detect: [ :each | each isKindOf: BlTextUnderlayAttribute ].
						aStyle := BlTextFontAndStyleBuilder new.
						anUnderlay applyOnFontAndStyleBuilder: aStyle theme: anEditor theme.
						aStyle background ]
					equals: aTheme status paleErrorBackgroundColor rawColor ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderDeprecationColorsWithTheme: aTheme [
	| aCoder anElement aScripter |
	aCoder := GtPharoMethodCoder new
			behavior: GtThemeExamples;
			sourceCodeSynchronously: (GtCoderExplicitStringSource new
					source: 'deprecatedShape
	^ BlCircle');
			yourself.
	anElement := aCoder asElement
			theme: aTheme;
			background: aTheme default contentBackground;
			yourself.
	aScripter := BlScripter new
			extent: 520 @ 100;
			element: anElement.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The deprecated class strike-through follows the editor foreground';
				id: GtSourceCoderEditorId;
				id: GtSourceCoderEditorInnerId;
				value: [ :anEditor | 
						| aText aPosition anAttribute aStyle |
						aText := anEditor editor text.
						aPosition := aText asString findString: 'BlCircle'.
						anAttribute := (aText attributesAt: aPosition)
								detect: [ :each | each isKindOf: BlTextDecorationAttribute ].
						aStyle := BlTextFontAndStyleBuilder new.
						anAttribute applyOnFontAndStyleBuilder: aStyle theme: anEditor theme.
						aStyle decoration color ]
					equals: [ :anEditor | anEditor theme editor pharoDeclaredVariableForeground rawColor ] ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderDynamicHighlightColorsWithTheme: aTheme [
	| aSource aCoder aScripter |
	aSource := 'highlightOccurrences
	| items |
	items := #(1 2 3).
	^ items at: 4 ifAbsent: [ items first ]'.
	aCoder := GtPharoMethodCoder new
			behavior: GtThemeExamples;
			sourceCodeSynchronously: (GtCoderExplicitStringSource new source: aSource);
			yourself.
	aScripter := GtPharoDynamicHighlightStylerExamples new
			scripterForBlock: [ aCoder asCoderViewModel ].
	aScripter space windowExtent: 520 @ 145.
	aScripter element
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	{'items at:' -> #('items :=' 'items at:' 'items first').
		'at: 4' -> #('at: 4' 'ifAbsent:')}
		do: [ :aCase | 
			aScripter
				doStep: [ :aStep | 
					aStep
						label: 'Move the cursor into ' , aCase key;
						action: [ :aViewModel | aViewModel moveCursorTo: (aSource findString: aCase key) + 1 ];
						onModel ].
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Occurrences use the editor highlight color';
						id: GtSourceCoderEditorId;
						value: [ :anEditor | 
								aCase value
									collect: [ :aFragment | 
										| aPosition anAttribute aStyle |
										aPosition := anEditor text asString findString: aFragment.
										anAttribute := (anEditor text attributesAt: aPosition)
												detect: [ :each | each isKindOf: GtPharoDynamicHighlightAttribute ].
										aStyle := BlTextFontAndStyleBuilder new.
										anAttribute applyOnFontAndStyleBuilder: aStyle theme: anEditor theme.
										aStyle background ] ]
							equals: (Array
									new: aCase value size
									withAll: aTheme editor occurrenceHighlight rawColor) ] ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderEvaluationMarkerColorsWithTheme: aTheme [
	| aSource aCoder aScripter |
	aSource := 'evaluatedValue
	^ 20 + 22'.
	aCoder := GtPharoMethodCoder forClass: self class source: aSource.
	aScripter := GtPharoMethodCoderByScripterExamples new
			scripterForBlock: [ aCoder asCoderViewModel ].
	aScripter extent: 570 @ 325.
	aScripter element
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter methodCoder
		select: '20 + 22'
			from: (aSource findString: '20 + 22') - 1
			to: aSource size;
		play.
	aScripter shortcut
		combination: BlKeyCombination primaryD;
		// GtSourceCoderEditorInnerId;
		play.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Clear the original text selection';
				// GtSourceCoderEditorId;
				action: [ :anEditor | 
					anEditor deselecter
						all;
						deselect ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The evaluation marker uses the default button border color';
				// GtSourceCoderEditorId;
				// BrButton;
				@ [ :aButton | aButton geometry isKindOf: BlEllipseGeometry ];
				value: [ :aButton | aButton background paint color blocResolveColorForTheme: aButton theme ]
					equals: aTheme button defaultBorderColor rawColor ].
	aScripter mouseMoveOver
		// GtSourceCoderEditorId;
		// BrButton;
		@ [ :aButton | aButton geometry isKindOf: BlEllipseGeometry ];
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The hovered evaluation marker uses the hovered button border color';
				// GtSourceCoderEditorId;
				// BrButton;
				@ [ :aButton | aButton geometry isKindOf: BlEllipseGeometry ];
				value: [ :aButton | aButton background paint color blocResolveColorForTheme: aButton theme ]
					equals: aTheme button hoveredBorderColor rawColor ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Hovering the evaluation marker highlights the evaluated expression';
				// GtSourceCoderEditorId;
				value: [ :anEditor | 
						| anAttribute aStyle |
						anAttribute := (anEditor text
								attributesAt: (aSource findString: '20 + 22'))
								detect: [ :each | each isKindOf: BlTextUnderlayAttribute ].
						aStyle := BlTextFontAndStyleBuilder new.
						anAttribute applyOnFontAndStyleBuilder: aStyle theme: anEditor theme.
						aStyle background ]
					equals: aTheme button textHighlightColor rawColor ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderExampleStatusColorsWithTheme: aTheme [
	| someCases aPane aScripter |
	someCases := {{#three.
				AssertionFailure.
				'assert:'.
				aTheme status failureBackgroundColor}.
			{#two.
				ZeroDivide.
				'/'.
				aTheme status errorBackgroundColor}}.
	aPane := BrVerticalPane new
			matchParent;
			cellSpacing: 8;
			theme: aTheme;
			background: aTheme default contentBackground;
			yourself.
	someCases
		do: [ :aCase | 
			| aClass aCoder |
			aClass := GtFiltersDummyObjectWithAllExampleStates.
			aCoder := GtPharoMethodCoder forMethod: aClass >> aCase first.
			aCoder example run.
			self assert: (aCoder example returnValue isKindOf: aCase second).
			aPane addChild: aCoder asElement as: aCase first ].
	aScripter := BlScripter new
			extent: 640 @ 300;
			element: aPane.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Example failures and errors use their status backgrounds';
				value: [ :aRoot | 
						someCases
							collect: [ :aCase | 
								| aCoderElement anEditor aText anUnderlay aStyle |
								aCoderElement := aRoot childNamed: aCase first.
								anEditor := aCoderElement withAllChildrenBreadthFirst
										detect: [ :each | each id = GtSourceCoderEditorId asBlocElementId ].
								aText := anEditor text.
								anUnderlay := (aText
										attributesAt: (aText asString findString: aCase third))
										detect: [ :each | each isKindOf: BlTextUnderlayAttribute ].
								aStyle := BlTextFontAndStyleBuilder new.
								anUnderlay applyOnFontAndStyleBuilder: aStyle theme: anEditor theme.
								{(anUnderlay paint blocResolveForTheme: anEditor theme) == aCase fourth.
									aStyle background} ] ]
					equals: (someCases
							collect: [ :aCase | 
								{true.
									aCase fourth rawColor} ]) ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderFoldableTextHighlightWithTheme: aTheme [
	| aCoder aScripter |
	aCoder := GtPharoMethodCoder
			forClass: self class
			source: 'foldNoiseExample
	self assert: true description: ''Always true''.
	^ 1'.
	aScripter := GtPharoDynamicHighlightStylerExamples new
			scripterForBlock: [ aCoder asCoderViewModel ].
	aScripter extent: 580 @ 175.
	aScripter element
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter mouseMoveOver
		label: 'Hover over the Assert fold control';
		// GtSourceCoderEditorId;
		// BrInlineExpanderElement;
		@ [ :anExpander | anExpander id = BlElementId noId ];
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Foldable code uses the editor highlight color';
				id: GtSourceCoderEditorId;
				value: [ :anEditor | 
						| aText anAttribute aStyle |
						aText := anEditor text.
						anAttribute := (aText attributesAt: (aText asString findString: 'assert:'))
								detect: [ :each | each isKindOf: BlTextHighlightAttribute ].
						aStyle := BlTextFontAndStyleBuilder new.
						anAttribute applyOnFontAndStyleBuilder: aStyle theme: anEditor theme.
						aStyle background ]
					equals: aTheme editor occurrenceHighlight rawColor ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderParenthesesHighlightWithTheme: aTheme [
	| aSource aCoder aScripter |
	aSource := 'parenthesesHighlight
	^ (10 + 20) * 3'.
	aCoder := GtPharoMethodCoder new
			behavior: GtThemeExamples;
			sourceCodeSynchronously: (GtCoderExplicitStringSource new source: aSource);
			yourself.
	aScripter := GtPharoDynamicHighlightStylerExamples new
			scripterForBlock: [ aCoder asCoderViewModel ].
	aScripter space windowExtent: 460 @ 135.
	aScripter element
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Move the cursor after the opening parenthesis';
				action: [ :aViewModel | aViewModel moveCursorTo: (aSource indexOf: $() ];
				onModel ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Matching parentheses use the editor highlight color';
				id: GtSourceCoderEditorId;
				value: [ :anEditor | 
						| aText anAttribute aStyle |
						aText := anEditor text.
						anAttribute := (aText attributesAt: (aText asString findString: '10 + 20'))
								detect: [ :each | each isKindOf: GtPharoParenthesesHighlightAttribute ].
						aStyle := BlTextFontAndStyleBuilder new.
						anAttribute applyOnFontAndStyleBuilder: aStyle theme: anEditor theme.
						aStyle background ]
					equals: aTheme editor occurrenceHighlight rawColor ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderPrintResultColorsWithTheme: aTheme [
	| aSource aCoder aScripter |
	aSource := 'printedValue
	^ 20 + 22'.
	aCoder := GtPharoMethodCoder forClass: self class source: aSource.
	aScripter := GtPharoMethodCoderByScripterExamples new
			scripterForBlock: [ aCoder asCoderViewModel ].
	aScripter extent: 560 @ 175.
	aScripter element
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter methodCoder
		select: '20 + 22'
			from: (aSource findString: '20 + 22') - 1
			to: aSource size;
		printIt;
		assertPrintItString: '42';
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The printed result uses the neutral background and editor focus border';
				// GtCoderPrintStringElementId;
				value: [ :aLabel | 
						{aLabel isFocused.
							aLabel background paint color blocResolveColorForTheme: aLabel theme.
							aLabel border paint color blocResolveColorForTheme: aLabel theme} ]
					equals: {true.
							aTheme status neutralBackgroundColor rawColor.
							aTheme editor focusedBorderColor rawColor} ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderPrintResultMenuButtonColorsWithTheme: aTheme [
	| aScripter |
	aScripter := self methodCoderPrintResultColorsWithTheme: aTheme.
	aScripter mouseMoveOver
		// GtCoderPrintStringElementId;
		/ BrButton;
		play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The Print it menu button uses the themed hover background';
				// GtCoderPrintStringElementId;
				/ BrButton;
				value: [ :aButton | aButton background paint color blocResolveColorForTheme: aButton theme ]
					equals: aTheme status neutralBackgroundColor rawColor darker ].
	aScripter mouseDown play.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The Print it menu button uses the themed pressed background';
				// GtCoderPrintStringElementId;
				/ BrButton;
				value: [ :aButton | aButton background paint color blocResolveColorForTheme: aButton theme ]
					equals: aTheme status neutralBackgroundColor rawColor darker darker ].
	aScripter mouseMoveOver
		// GtSourceCoderEditorId;
		play.
	aScripter mouseUp play.
	aScripter mouseMoveOver
		// GtCoderPrintStringElementId;
		/ BrButton;
		play.
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderPrintResultTooltipColorsWithTheme: aTheme [
	| aScripter someKeys |
	aScripter := self methodCoderPrintResultColorsWithTheme: aTheme.
	aScripter extent: 620 @ 235.
	aScripter mouseMoveOver
		// GtCoderPrintStringElementId;
		/ #label;
		play.
	someKeys := #('ctrl/cmd + c' 'ctrl/cmd + i' 'enter' 'backspace').
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The Print it shortcut labels use the themed neutral background';
				onSpaceRoot;
				// BrMenuSteppedElement;
				// BrEditor;
				value: [ :aTooltip | 
						| aText aString |
						aText := aTooltip text.
						aString := aText asString.
						someKeys
							collect: [ :aKey | 
								| aStyle |
								aStyle := BlTextFontAndStyleBuilder new.
								(aText attributesAt: (aString findString: aKey))
									do: [ :anAttribute | anAttribute applyOnFontAndStyleBuilder: aStyle theme: aTooltip theme ].
								aKey -> aStyle background ] ]
					equals: (someKeys
							collect: [ :aKey | aKey -> aTheme status neutralBackgroundColor rawColor ]) ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderSyntaxErrorColorsWithTheme: aTheme [
	| aScripter |
	aScripter := GtPharoSnippetCoderByScripterExamples new
			scripterForBlock: [ GtPharoMethodCoder forNewMethod: self class ].
	aScripter space windowExtent: 540 @ 220.
	aScripter element
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter clickStep: [ :aStep | aStep // GtSourceCoderEditorId ].
	(aScripter type: 'broken ^ (1 + 2') play.
	aScripter clickStep: [ :aStep | aStep // GtMethodCoderSaveActionId ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The syntax error popup uses the standard themed border';
				onSpaceRoot;
				onDropdown: true;
				// GtSourceCoderErrorContentElementId;
				value: [ :aContent | 
						| aMenu |
						aMenu := aContent parent.
						aMenu border paint color blocResolveColorForTheme: aMenu theme ]
					equals: aTheme button defaultBorderColor rawColor ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The syntax error marker uses the themed error color';
				// GtSourceCoderErrorButtonElementId;
				value: [ :aButton | aButton background paint color blocResolveColorForTheme: aButton theme ]
					equals: aTheme status errorBackgroundColor rawColor ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The open syntax error popup keeps the themed error marker';
				onSpaceRoot;
				onDropdown: true;
				// GtSourceCoderErrorContentElementId;
				value: [ :aContent | 
						| aHandle |
						aHandle := aContent parent children
								detect: [ :each | each isKindOf: BrButton ].
						aHandle background paint color blocResolveColorForTheme: aHandle theme ]
					equals: aTheme status errorBackgroundColor rawColor ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The syntax error message uses the themed label foreground';
				onSpaceRoot;
				onDropdown: true;
				// GtSourceCoderErrorContentElementId;
				// BlTextElement;
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
					equals: aTheme label defaultTextForeground rawColor ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> methodCoderTimeLimitColorsWithTheme: aTheme [
	| aCoder anElement aScripter |
	aCoder := GtPharoMethodCoder
			forMethod: GtCoderExampleTimeLimitStylerExamples >> #methodWithTimeLimit.
	anElement := aCoder asElement
			theme: aTheme;
			background: aTheme default contentBackground;
			yourself.
	aScripter := BlScripter new
			extent: 520 @ 145;
			element: anElement.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The duration annotation uses the theme foreground';
				id: GtSourceCoderEditorId;
				// BlTextElement;
				@ [ :aLabel | aLabel text asString = ' ms (2 minutes)' ];
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
					equals: aTheme button disabledTextColor rawColor ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> newWorldUsesDefaultTheme: aTheme after: anInitialTheme [
	| previousDefault initialWorld newWorld |
	previousDefault := BlTheme default.
	BlElement new.
	[ BlTheme default: anInitialTheme.
	initialWorld := GtWorld new.
	BlTheme default: aTheme.
	newWorld := GtWorld new ] ensure: [ BlTheme default: previousDefault ].
	self
		assert: newWorld root theme == aTheme
		description: [ 'The new world root should use the new default theme' ].
	self
		assert: newWorld root children first theme == aTheme
		description: [ 'The new world content should use the new default theme' ].
	self
		assert: initialWorld root theme == anInitialTheme
		description: [ 'The initial world root should retain its theme' ].
	self
		assert: (newWorld root background paint color blocResolveColorForTheme: aTheme)
		equals: (aTheme default appBackground blocResolveColorForTheme: aTheme).
	^ newWorld
]

{ #category : #examples }
GtThemeExamples >> notificationBadgeAndCardColorsWithTheme: aTheme switchingTo: anotherTheme [
	| aFixture aScripter themes aBadge |
	aFixture := GtNotificationBadgeByScripterExamples new.
	aScripter := aFixture objectNotificationInSpace.
	themes := {aTheme.
			anotherTheme}.
	aBadge := (aScripter root query // GtNotificationsBadgeElement) anyOne.
	self assert: aBadge isDropdownVisible not.
	themes
		do: [ :aLocalTheme | 
			aScripter root
				theme: aLocalTheme;
				background: aLocalTheme default contentBackground.
			aScripter pulseUntilReady.
			self assert: aBadge badgeElement theme == aLocalTheme.
			self assertBadgeColorsOf: aBadge badgeElement in: aBadge badgeContainer ].
	aFixture clickOnBadgeIn: aScripter do: [ :aStep |  ].
	themes
		reverseDo: [ :aLocalTheme | 
			aScripter root theme: aLocalTheme.
			aScripter pulseUntilReady.
			self assert: aBadge isDropdownVisible.
			self assert: aBadge dropdownBadgeElement theme == aLocalTheme.
			self
				assertBadgeColorsOf: aBadge dropdownBadgeElement
				in: aBadge dropdownBadgeContainer.
			self assertNotificationCardColorsIn: aScripter ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> notificationListColorsWithTheme: aTheme switchingTo: anotherTheme [
	| aList aScripter |
	aList := GtNotificationsListElementExamples new
			notificationsListElement_FiveNotifications.
	aScripter := BlScripter new extent: 520 @ 540.
	aScripter root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter element: aList.
	{aTheme.
		anotherTheme.
		aTheme}
		do: [ :eachTheme | 
			aScripter root
				theme: eachTheme;
				background: eachTheme default contentBackground.
			aScripter pulseUntilReady.
			self assertNotificationProgressColorsIn: aList.
			self assertNotificationDismissIconColorIn: aList ].
	^ aScripter
]

{ #category : #'examples - coder' }
GtThemeExamples >> packageCoderTitleFontsWithTheme: aTheme [
	| aPackage aTag aPackageElement aTagElement aScripter |
	aPackage := GtPharoBehaviorCoder package.
	aTag := GtPharoBehaviorCoder packageTag.
	aPackageElement := (GtPharoPackageCoder forPackage: aPackage) asCoderViewModel
			asElement.
	aTagElement := (GtPharoPackageTagCoder forPackageTag: aTag) asElement.
	aScripter := BlScripter new
			element: (BrHorizontalPane new
					matchParent;
					addChildren: {aPackageElement.
							aTagElement};
					yourself).
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the theme to the package and package tag coders';
				block: [ aScripter root
						theme: aTheme;
						background: aTheme default contentBackground ] ].
	self
		assertCoderTitleFontsUpdateIn: aScripter
		targets: {[ :aStep | aStep // GtPackageCoderPackageNameId ].
				[ :aStep | 
				aStep
					// GtPharoPackageTagCoderElement;
					// BrEditableLabel;
					@ [ :aLabel | aLabel text asString = aTag name asString ] ]}.
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> phlowForwarderRenderingForegroundWithTheme: aTheme [
	| aView aForwarder aScripter |
	aView := GtPhlowForwarderView new
			object: AsyncPendingFuture new;
			view: #gtPrintFor:.
	aForwarder := aView asElementDo: [ :anElement | anElement ].
	aScripter := BlScripter new.
	aScripter space root theme: aTheme.
	[ aScripter setElement: aForwarder.
	aScripter wait
		forCondition: [ aForwarder
					childWithId: #'phlow--forwarder-container'
					ifFound: [ :aContainer | 
						aContainer children
							anySatisfy: [ :aChild | aChild visibility = BlVisibility visible ] ]
					ifNone: [ false ] ]
			pulseDuring: 5 seconds;
		playNoPulse.
	aScripter check
		label: 'Check the pending forwarder label foreground';
		// #'phlow--forwarder-container';
		// BlAttributedTextElement;
		@ [ :aGlyph | aGlyph text asString beginsWith: 'Rendering' ];
		value: [ :aGlyph | self resolvedTextForegroundOf: aGlyph ]
			equals: (aTheme label metadataTextForeground blocResolveColorForTheme: aTheme);
		playNoPulse ] ensure: [ aForwarder cancelHard interrupt ].
	^ aScripter
]

{ #category : #private }
GtThemeExamples >> resolvedTextFontStyleOf: anElement at: anIndex [
	| aStyle |
	aStyle := BlTextFontAndStyleBuilder new.
	(anElement text attributesAt: anIndex)
		do: [ :anAttribute | anAttribute applyOnFontAndStyleBuilder: aStyle theme: anElement theme ].
	^ aStyle
]

{ #category : #'asserting - theme' }
GtThemeExamples >> resolvedTextForegroundOf: aGlyph [
	| aForeground |
	aForeground := (aGlyph text attributesAt: 1)
			detect: [ :anAttribute | anAttribute isKindOf: BlTextForegroundAttribute ]
			ifNone: [ nil ].
	^ aForeground
		ifNil: [ (aGlyph defaultTextForeground ifNil: [ Color black ])
				blocResolveColorForTheme: aGlyph theme ]
		ifNotNil: [ aForeground paint blocResolveColorForTheme: aGlyph theme ]
]

{ #category : #examples }
GtThemeExamples >> scripterSourceReferenceColorsWithTheme: aTheme [
	| aMethod aSource aStart aReference anElement aPane aScripter aSearchDecoration |
	aMethod := ProtoObject >> #isNil.
	aSource := aMethod sourceCode.
	aStart := aSource findString: 'false' startingAt: (aSource indexOf: $^).
	aReference := BlDevScripterReference
			method: aMethod asRingDefinition
			interval: (aStart to: aStart + 4).
	anElement := (aReference gtReferenceFor: GtPhlowView empty)
			asElementDo: [ :each | each ].
	aPane := BrVerticalPane new
			matchParent;
			theme: aTheme;
			background: aTheme default contentBackground;
			addChild: anElement;
			yourself.
	aScripter := BlScripter new
			extent: 520 @ 155;
			element: aPane.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aSearchDecoration := GtSourceReferenceHighlighter highlightAttribute decoration.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The source reference uses the search underline';
				id: GtSourceCoderEditorId;
				value: [ :anEditor | 
						| someAttributes anUnderline aDecoration |
						someAttributes := anEditor text attributesAt: aStart.
						anUnderline := someAttributes
								detect: [ :each | each isKindOf: BlTextDecorationAttribute ]
								ifNone: [ nil ].
						aDecoration := anUnderline
								ifNotNil: [ | aStyle |
									aStyle := BlTextFontAndStyleBuilder new.
									anUnderline applyOnFontAndStyleBuilder: aStyle theme: anEditor theme.
									aStyle decoration ].
						{aDecoration
								ifNotNil: [ {aDecoration type.
										aDecoration thickness.
										aDecoration color} ].
							someAttributes
								anySatisfy: [ :each | each isKindOf: BlTextUnderlayAttribute ]} ]
					equals: {{aSearchDecoration type.
								aSearchDecoration thickness.
								aTheme editor sourceReferenceHighlight rawColor}.
							false} ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> spotterBrokenSearchColorsWithTheme: aTheme [
	| aScripter anErrorForeground |
	aScripter := GtSpotterByScripterExamples new
			spotterElementOnStartWithExceptionsInSearch.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the Spotter theme';
				block: [ :aSpotter | aSpotter theme: aTheme ] ].
	anErrorForeground := aTheme status errorTextForeground
			blocResolveColorForTheme: aTheme.
	{true.
		false}
		withIndexDo: [ :isSelected :anIndex | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: (isSelected
								ifTrue: [ 'Check the selected error row foreground' ]
								ifFalse: [ 'Check the unselected error row foreground' ]);
						id: GtSpotterBrokenSearchElementId index: anIndex;
						value: [ :aRow | 
								{aRow states hasState: BlElementState selected.
									self resolvedTextForegroundOf: aRow children first aptitude label} ]
							equals: {isSelected.
									anErrorForeground} ] ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> spotterIconPreviewColorsWithTheme: aTheme [
	| aScripter |
	aScripter := GtSpotterByScripterExamples new
			spotterElementOnStart: BrGlamorousVectorIcons.
	aScripter element theme: aTheme.
	aScripter space root theme: aTheme.
	aScripter
		assertStep: [ :aStep | 
			aStep
				label: 'Show the selected Vector Icons result';
				// GtSpotterPreviewElementId;
				// BrEditor;
				satisfies: [ :anEditor | anEditor text asString beginsWith: 'BrGlamorousVectorIcons ' ] ];
		checkStep: [ :aStep | 
			aStep
				label: 'Check the icon preview code editor background';
				// GtSpotterPreviewElementId;
				// BrEditor;
				value: [ :anEditor | anEditor background paint color blocResolveColorForTheme: anEditor theme ]
					equals: (aTheme default contentBackground blocResolveColorForTheme: aTheme) ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> spotterLegacyDropdownBackgroundWithTheme: aTheme [
	| aScripter |
	aScripter := BlScripter new
			element: (BrFrame new
					matchParent;
					addChild: GtSpotterDropdownButtonStencil new createOld;
					yourself).
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Apply the theme to the dropdown root';
				onSpaceRoot;
				block: [ :aRoot | aRoot theme: aTheme ] ].
	aScripter
		clickStep: [ :aStep | 
			aStep
				label: 'Open the legacy Spotter dropdown';
				// BrButton ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'The dropdown uses the secondary header background';
				onSpaceRoot;
				// BrAnchoredElement;
				value: [ :anElement | anElement background paint color blocResolveColorForTheme: anElement theme ]
					equals: (aTheme header secondaryBackgroundColor blocResolveColorForTheme: aTheme) ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> spotterRenderingForegroundWithTheme: aTheme [
	| aPreview aScripter aPreviewTitle |
	aTheme label constantAt: #summaryTextForeground put: Color magenta.
	aTheme themeModified.
	aPreview := GtStreamingSpotterPreviewElement new
			theme: aTheme;
			background: aTheme default contentBackground;
			yourself.
	aScripter := BlScripter new
			extent: 380 @ 160;
			element: aPreview;
			yourself.
	aPreviewTitle := 'Preview title'.
	[ aScripter do
		label: 'Wait for a Spotter preview';
		block: [ aPreview asyncFuture future: AsyncPendingFuture new ];
		playPulseOnce.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Use the metadata foreground while rendering';
				// BlAttributedTextElement;
				value: [ :aGlyph | 
						{aGlyph text asString beginsWith: 'Rendering'.
							self resolvedTextForegroundOf: aGlyph} ]
					equals: {true.
							aTheme label metadataTextForeground blocResolveColorForTheme: aTheme} ].
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Display the completed Spotter preview';
				block: [ aPreview asyncFuture
						future: (AsyncReadyFuture value: aPreviewTitle -> BlElement new) ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Use the summary foreground for the preview title';
				// BlAttributedTextElement;
				value: [ :aGlyph | 
						{aGlyph text asString.
							self resolvedTextForegroundOf: aGlyph} ]
					equals: {aPreviewTitle.
							aTheme label summaryTextForeground blocResolveColorForTheme: aTheme} ] ]
		ensure: [ aPreview asyncFuture cancelHard interrupt ].
	^ aScripter
]

{ #category : #debugger }
GtThemeExamples >> stackDebuggerPanePaintsWithTheme: aTheme [
	| aDebugger aBytecodeDebugger aScripter aBorder |
	aDebugger := GtStackDebuggerElement new.
	aBytecodeDebugger := GtBytecodeDebugger new.
	aScripter := BlScripter new
			element: (BrHorizontalPane new
					theme: aTheme;
					background: aTheme default contentBackground;
					matchParent;
					addChildren: {aDebugger.
							aBytecodeDebugger}).
	aBorder := aTheme default subtleBorderColor blocResolveColorForTheme: aTheme.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Both debugger layouts use subtle pane borders';
				value: [ :aRoot | 
						| thePanes |
						thePanes := {aDebugger stackPane.
								aDebugger codePane.
								aDebugger detailsPane.
								aBytecodeDebugger stackPane.
								aBytecodeDebugger codePane.
								aBytecodeDebugger bytecodesPane.
								aBytecodeDebugger detailsPane}.
						thePanes
							collect: [ :each | each border paint color blocResolveColorForTheme: each theme ] ]
					equals: (Array new: 7 withAll: aBorder) ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> worldCardColorsWithTheme: aTheme [
	| aScripter aCard aTarget |
	aScripter := GtWorldByScripterExamples new worldElementInScripter.
	aCard := (GtHomeCard new
			title: 'World card';
			description: 'World card colors') cardElement.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Show a card on the World home';
				block: [ :aWorld | 
					(aWorld query // GtHome) anyOne addChildFirst: aCard.
					aWorld theme: aTheme ] ].
	aTarget := [ :aStep | 
		aStep
			// GtHome;
			// #'card-container';
			@ [ :anElement | anElement == aCard ] ].
	aScripter
		checkStep: [ :aStep | 
			aTarget value: aStep.
			aStep
				label: 'Check the World card background';
				value: [ :anElement | anElement background paint color blocResolveColorForTheme: anElement theme ]
					equals: (aTheme button defaultBackground blocResolveColorForTheme: aTheme) ];
		mouseMoveOverStep: [ :aStep | 
			aStep label: 'Hover over the World card'.
			aTarget value: aStep ];
		checkStep: [ :aStep | 
			aTarget value: aStep.
			aStep
				label: 'Check the World card hover border';
				value: [ :anElement | anElement border paint color blocResolveColorForTheme: anElement theme ]
					equals: (aTheme button hoveredBorderColor blocResolveColorForTheme: aTheme) ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> worldCoderWithTheme: aTheme [
	| aScripter aWorldExamples aForeground aMethodTarget |
	aScripter := self worldSpotterScripterWithTheme: aTheme.
	aWorldExamples := GtWorldByScripterExamples new.
	aWorldExamples
		actOnWorldSpotterCandidateSatisfying: [ :anItem | anItem = Character ]
		in: aScripter.
	aWorldExamples
		assertNewWorldTabIn: aScripter
		hasLabelAndStableIcon: 'Character'.
	aForeground := aTheme label defaultTextForeground
			blocResolveColorForTheme: aTheme.
	self
		assertLabels: #('Packages' 'Classes' 'Superclass:' 'Package:' 'Tag:')
			foreground: (aTheme label metadataTextForeground
					blocResolveColorForTheme: aTheme)
			in: aScripter;
		assertLabels: #('Methods up to' 'Category' 'Instance slots')
			foreground: aForeground
			in: aScripter.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Coder superclass name';
				// GtPharoBehaviorDefinitionCoderElement;
				// BrTextElementWithCursors;
				@ [ :aLabel | aLabel text asString = 'Magnitude' ];
				value: [ :aLabel | self resolvedTextForegroundOf: aLabel ]
					equals: (aTheme editor defaultTextForeground blocResolveColorForTheme: aTheme) ].
	{'filter--name-1' -> aTheme button fadedBackgroundColor.
		'filter--add' -> aTheme button defaultBackground}
		do: [ :anExpectation | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the Coder filter background for ' , anExpectation key;
						// GtFilterItemsElement;
						// BlElement;
						@ [ :anElement | anElement id asString includesSubstring: anExpectation key ];
						value: [ :anElement | anElement background paint color blocResolveColorForTheme: anElement theme ]
							equals: (anExpectation value blocResolveColorForTheme: aTheme) ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Coder definition expander';
				// GtPharoBehaviorDefinitionCoderElement;
				/ #sidebar;
				// GtSourceCoderExpanderToggleId;
				/ #mainBar;
				value: [ :aBar | aBar background paint color blocResolveColorForTheme: aBar theme ]
					equals: (aTheme button fadedBackgroundColor blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the World Coder tab icon';
				// GtWorldTabGroupId;
				value: [ :aTabGroup | 
						| anIcon |
						anIcon := aTabGroup tabs second widget childNamed: #icon.
						{anIcon background paint color blocResolveColorForTheme: anIcon theme.
							anIcon border paint color blocResolveColorForTheme: anIcon theme} ]
					equals: {aForeground.
							aForeground} ].
	GtWorldByScripterExamples new hoverCoderFilterIn: aScripter.
	self
		assertCloseIconIn: aScripter
		target: [ :aStep | 
			aStep
				// GtFilterItemsElement;
				// (GtFilterNameId indexed: 2);
				// GtFilterRemoveItemElementId ].
	self assertClassCoderTitleFontUpdatesIn: aScripter.

	aMethodTarget := [ :aStep | aStep on: GtExpandableMethodCoderElement index: 1 ].
	self
		assertCollapsedMethodCoderCodeFontUpdatesIn: aScripter
		target: aMethodTarget.
	aScripter
		mouseMoveOverStep: [ :aStep | 
			aStep label: 'Hover over the first Method Coder'.
			aMethodTarget value: aStep ].
	aScripter
		checkStep: [ :aStep | 
			aStep label: 'Check the Method Coder hover shadow'.
			aMethodTarget value: aStep.
			aStep
				value: [ :aMethodCoder | 
					| aShadow |
					aShadow := aMethodCoder effect.
					{aShadow class.
						aShadow color} ]
				equals: [ :aMethodCoder | 
					{BrGlamorousShadowEffect.
						aMethodCoder theme default defaultShadowColor} ] ].
	aScripter
		clickStep: [ :aStep | 
			aStep label: 'Focus the first Method Coder'.
			aMethodTarget value: aStep.
			aStep onBreadthFirstChildOfClass: GtSourceCoderCollapsedContentElement ].
	aScripter
		checkStep: [ :aStep | 
			aStep label: 'Check the focused Method Coder shadow'.
			aMethodTarget value: aStep.
			aStep
				value: [ :aMethodCoder | 
					| aShadow |
					aShadow := aMethodCoder effect.
					{aShadow class.
						aShadow color} ]
				equals: [ :aMethodCoder | 
					{BrGlamorousFocusedShadowEffect.
						aMethodCoder theme default focusedShadowColor} ] ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> worldMenuIconColorsWithTheme: aTheme switchingTo: anotherTheme [
	| aWorldExamples aScripter |
	aWorldExamples := GtWorldByScripterExamples new.
	aScripter := aWorldExamples worldElementInScripter.
	aScripter extent: 1100 @ 710.
	aScripter element theme: aTheme.
	aScripter space root
		theme: aTheme;
		background: aTheme default contentBackground.
	aScripter pulse.
	aWorldExamples openWorldMenuIn: aScripter.
	self assertWorldMenuIconColorsIn: aScripter.
	{anotherTheme.
		aTheme}
		do: [ :aLocalTheme | 
			aScripter
				doStep: [ :aStep | 
					aStep
						label: 'Switch the theme with the world menu open';
						onSpaceRoot;
						block: [ :aRoot | 
							aScripter element theme: aLocalTheme.
							aRoot
								theme: aLocalTheme;
								background: aLocalTheme default contentBackground ] ].
			self assertWorldMenuIconColorsIn: aScripter ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> worldSectionCardColorsWithTheme: aTheme [
	| aSection aScripter aHeading aToolCard anAddCard aWidthCard aSizeCard aUrlCard aRoot aKnowledgeBaseTabs |
	aSection := GtHomeToolsSection new.
	aHeading := aSection newSectionTitle: 'Example section'.
	aToolCard := (aSection
			newToolCardWithTitle: 'Browse'
			icon: BrGlamorousVectorIcons browse asElement
			action: [  ]
			description: 'Open a browser') id: #'tool-card'.
	anAddCard := (aSection
			newAddCardWithTooltip: 'Add a card'
			size: 135 @ 100
			action: [  ]) id: #'add-card'.
	aKnowledgeBaseTabs := GtHomeLepiterKnowledgeBaseTabGroupElement new.
	aWidthCard := (aSection
			newHeaderCardWithTitle: 'Width card'
			description: 'A fixed-width card'
			width: 210
			content: (BrHorizontalPane new
					hFitContent;
					vFitContent;
					addChildren: {aKnowledgeBaseTabs createTableOfContentsTabElement.
							aKnowledgeBaseTabs createDailyNotesTabElement})
			action: [  ]) id: #'width-card'.
	aSizeCard := (aSection
			newHeaderCardWithTitle: 'Size card'
			description: 'A fixed-size card'
			size: 140 @ 80
			content: (BrLabel new
					aptitude: BrGlamorousLabelAptitude;
					text: 'Fixed size')
			action: [  ]) id: #'size-card'.
	aUrlCard := (aSection
			newUrlCardWithTitle: 'Documentation'
			description: 'Read the documentation'
			url: 'https://gtoolkit.com') id: #'url-card'.
	aRoot := BrVerticalPane new
			matchParent;
			background: aTheme default appBackground;
			addChild: aHeading;
			addChild: (BrHorizontalPane new
					hMatchParent;
					vFitContent;
					addChildren: {aToolCard.
							anAddCard});
			addChild: (BrHorizontalPane new
					hMatchParent;
					vFitContent;
					addChildren: {aWidthCard.
							aSizeCard.
							aUrlCard}).
	aScripter := BlScripter new extent: 740 @ 340.
	aScripter root theme: aTheme.
	aScripter element: aRoot.
	self
		assertLabels: #('Example section' 'Read the documentation')
			foreground: (aTheme label metadataTextForeground
					blocResolveColorForTheme: aTheme)
			in: aScripter;
		assertLabels: #('Table of contents' 'Pages')
			foreground: (aTheme label defaultTextForeground
					blocResolveColorForTheme: aTheme)
			in: aScripter.
	{#'width-card' -> aTheme button defaultBackground.
		#'size-card' -> aTheme button defaultBackground.
		#'url-card' -> aTheme button defaultBackground}
		do: [ :anExpectation | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the surface of ' , anExpectation key;
						id: anExpectation key;
						value: [ :aCard | aCard background paint color blocResolveColorForTheme: aCard theme ]
							equals: (anExpectation value blocResolveColorForTheme: aTheme) ] ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the tool card shadow';
				id: #'tool-card';
				value: [ :aCard | aCard effect color blocResolveColorForTheme: aCard theme ]
					equals: (aTheme default defaultShadowColor blocResolveColorForTheme: aTheme) ];
		checkStep: [ :aStep | 
			aStep
				label: 'Check the add card icon foreground';
				id: #'add-card';
				// BrButton;
				value: [ :aButton | aButton icon background paint color blocResolveColorForTheme: aButton theme ]
					equals: (aTheme button defaultTextForeground blocResolveColorForTheme: aTheme) ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> worldSpotterScripterWithTheme: aTheme [
	| aScripter |
	aScripter := self emptyWorldSpotterScripterWithTheme: aTheme.
	aScripter
		typeStep: [ :aStep | 
			aStep
				label: 'Type the search query';
				text: 'Character' ].
	^ aScripter
]

{ #category : #examples }
GtThemeExamples >> worldSpotterWithTheme: aTheme [
	| aScripter aContentColor aMetadataColor |
	aScripter := self emptyWorldSpotterScripterWithTheme: aTheme.
	aContentColor := aTheme default contentBackground
			blocResolveColorForTheme: aTheme.
	aMetadataColor := aTheme label metadataTextForeground
			blocResolveColorForTheme: aTheme.
	self
		assertLabels: #('Spotter')
		foreground: aMetadataColor
		in: aScripter.
	{GtStreamingSpotterHeaderElement.
		GtStreamingSpotterBreadcrumb}
		do: [ :anElementClass | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the Spotter header content background';
						onSpaceRoot;
						// anElementClass;
						value: [ :anElement | anElement background paint color blocResolveColorForTheme: anElement theme ]
							equals: aContentColor ] ].
	self assertWorldSpotterSearchFieldIn: aScripter.
	aScripter
		typeStep: [ :aStep | 
			aStep
				label: 'Type the search query';
				text: 'Character' ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Spotter popover surface, shadow and border';
				onSpaceRoot;
				// BrMenuSteppedElement;
				value: [ :aPopover | 
						{aPopover background paint color blocResolveColorForTheme: aPopover theme.
							aPopover effect color blocResolveColorForTheme: aPopover theme.
							aPopover border paint color blocResolveColorForTheme: aPopover theme} ]
					equals: {aContentColor.
							aTheme default defaultShadowColor blocResolveColorForTheme: aTheme.
							aTheme button defaultBorderColor blocResolveColorForTheme: aTheme} ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the World conversations icon outline';
				// #'world-conversations-button';
				// #icon;
				value: [ :anIcon | anIcon border paint color blocResolveColorForTheme: anIcon theme ]
					equals: (aTheme label defaultTextForeground blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Spotter editor caret';
				onSpaceRoot;
				// GtStreamingSpotterSearchField;
				// BrCursorElement;
				value: [ :aCaret | aCaret background paint color blocResolveColorForTheme: aCaret theme ]
					equals: (aTheme editor defaultTextForeground blocResolveColorForTheme: aTheme) ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the Spotter results scrollbar thumb';
				onSpaceRoot;
				// GtStreamingSpotterPager;
				// #verticalScrollbar;
				// #thumb;
				value: [ :aThumb | aThumb background paint color blocResolveColorForTheme: aThumb theme ]
					equals: (aTheme button fadedBackgroundColor blocResolveColorForTheme: aTheme) ].
	^ aScripter
]
