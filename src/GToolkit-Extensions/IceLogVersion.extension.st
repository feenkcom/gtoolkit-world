Extension { #name : #IceLogVersion }

{ #category : #'*GToolkit-Extensions' }
IceLogVersion >> gtInImageDiffElement [
	| behavior compiledMethod beforeSource afterSource |
	behavior := self definition methodClass.
	compiledMethod := self definition compiledMethod.
	beforeSource := self source.
	afterSource := compiledMethod
			ifNil: [ '' ]
			ifNotNil: [ String
					streamContents: [ :stream | 
						(stream << '"protocol: ' << compiledMethod protocolName)
							<< '"';
							cr;
							<< compiledMethod sourceCode ] ].
	behavior
		ifNotNil: [ ^ (GtMethodDiffElement
				forClass: behavior
				from: beforeSource
				to: afterSource
				using: GtSmaCCDiffSplitter forPharo)
				asScrollableDiffFromLabel: 'Repository:'
				toLabel: 'Working Copy (in-image version):' ].
	^ (GtDiffElementWithLabelStencil new
		fromLabelText: 'Repository:';
		toLabelText: 'Working Copy (in-image version):';
		change: (GtDiffBuilder
				computeDifferencesFrom: beforeSource
				to: afterSource
				using: GtSmaCCDiffSplitter forPharo);
		styler: GtPharoParser gtStyler) create
]

{ #category : #'*GToolkit-Extensions' }
IceLogVersion >> gtViewDiffWithInImageVersionFor: aView [
	<gtView>
	^ aView explicit
		title: 'Diff (with in-image version)';
		priority: 19;
		stencil: [ self gtInImageDiffElement ]
]
