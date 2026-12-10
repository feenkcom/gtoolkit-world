Class {
	#name : #GtLWorldConversationActivityIconExamples,
	#superclass : #Object,
	#category : #'GToolkit-World-Examples'
}

{ #category : #examples }
GtLWorldConversationActivityIconExamples >> activeAndNeedsInputIcon [
	<gtExample>
	^ self iconShowing: #(active inputNeeded)
]

{ #category : #examples }
GtLWorldConversationActivityIconExamples >> activeIcon [
	<gtExample>
	^ self iconShowing: #(active)
]

{ #category : #examples }
GtLWorldConversationActivityIconExamples >> defaultIcon [
	<gtExample>
	^ self iconShowing: #()
]

{ #category : #private }
GtLWorldConversationActivityIconExamples >> iconShowing: someStates [
	| dropdown button icon |
	dropdown := GtLWorldConversationOverviewDropdown new.
	button := dropdown childNamed: #'world-conversations-button'.
	dropdown updateActivityOn: button counts: (Bag withAll: someStates).
	icon := button icon.
	self assert: icon border width equals: 1.5.
	self assert: icon background isTransparent equals: someStates isEmpty.
	someStates
		ifNotEmpty: [ | expectedColor status |
			status := icon theme status.
			expectedColor := status successBackgroundColor.
			(someStates includes: #active)
				ifTrue: [ expectedColor := status activityBackgroundColor ].
			(someStates includes: #inputNeeded)
				ifTrue: [ expectedColor := status notificationBadgeBackground ].
			self
				assert: (icon background paint color blocResolveColorForTheme: icon theme)
				equals: (expectedColor blocResolveColorForTheme: icon theme) ].
	^ icon asScalableElement
		size: 96 @ 96;
		background: icon theme default backdropBackground
]

{ #category : #examples }
GtLWorldConversationActivityIconExamples >> needsInputIcon [
	<gtExample>
	^ self iconShowing: #(inputNeeded)
]

{ #category : #examples }
GtLWorldConversationActivityIconExamples >> readyIcon [
	<gtExample>
	^ self iconShowing: #(ready)
]
