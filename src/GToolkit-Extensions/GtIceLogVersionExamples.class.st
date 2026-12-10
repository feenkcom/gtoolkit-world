Class {
	#name : #GtIceLogVersionExamples,
	#superclass : #Object,
	#category : #'GToolkit-Extensions-Examples'
}

{ #category : #private }
GtIceLogVersionExamples >> currentMethod [
	^ self class
]

{ #category : #examples }
GtIceLogVersionExamples >> diffAgainstInImageMethod [
	<gtExample>
	| scripter |
	scripter := self methodDiffForHistoricalSelector: #currentMethod.
	scripter
		checkStep: [ :step | 
			step
				// GtMethodDiffElement;
				// GtDiffNewTextId;
				do: [ :editor | 
					self
						assert: editor text asString
						equals: '"protocol: private"' , String cr , (self class >> #currentMethod) sourceCode ] ].
	{GtDiffOldTextId.
		GtDiffNewTextId}
		do: [ :editorId | 
			scripter
				clickStep: [ :step | 
					step
						// GtMethodDiffElement;
						// editorId;
						// (GtPharoMethodExpanderId indexed: 1) ].
			scripter
				assertStep: [ :step | 
					step
						exists;
						// GtMethodDiffElement;
						// editorId;
						// (GtPharoEmbeddedMethodId indexed: 1) ] ].
	^ scripter
]

{ #category : #examples }
GtIceLogVersionExamples >> diffWithMissingInImageMethod [
	<gtExample>
	| scripter |
	scripter := self methodDiffForHistoricalSelector: #missingInImageFixture.
	scripter
		checkStep: [ :step | 
			step
				// GtMethodDiffElement;
				// GtDiffNewTextId;
				do: [ :editor | self assert: editor text asString isEmpty ] ].
	scripter
		assertStep: [ :step | 
			step
				exists;
				// GtMethodDiffElement;
				// GtDiffOldTextId;
				// (GtPharoMethodExpanderId indexed: 1) ].
	^ scripter
]

{ #category : #private }
GtIceLogVersionExamples >> methodDiffForHistoricalSelector: aSelector [
	| definition version scripter |
	definition := MCMethodDefinition
			className: self class name
			classIsMeta: false
			selector: aSelector
			category: 'historical'
			timeStamp: ''
			source: aSelector asString , String cr , String tab , '^ self yourself'.
	version := IceLogVersion commit: nil definition: definition asRingDefinition.
	scripter := BlScripter new extent: 800 @ 400.
	(version gtViewDiffWithInImageVersionFor: GtPhlowView empty)
		asElementDo: [ :element | scripter element: element ].
	scripter
		checkStep: [ :step | 
			step
				// GtMethodDiffElement;
				do: [ :diff | 
					self assert: diff fromLabel equals: 'Repository:'.
					self assert: diff toLabel equals: 'Working Copy (in-image version):' ] ].
	scripter
		checkStep: [ :step | 
			step
				// GtMethodDiffElement;
				// GtDiffOldTextId;
				do: [ :editor | self assert: editor text asString equals: version source ] ].
	^ scripter
]
