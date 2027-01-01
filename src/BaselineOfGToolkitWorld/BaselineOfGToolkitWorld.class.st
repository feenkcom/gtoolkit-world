Class {
	#name : #BaselineOfGToolkitWorld,
	#superclass : #BaselineOf,
	#category : #BaselineOfGToolkitWorld
}

{ #category : #baseline }
BaselineOfGToolkitWorld >> baseline: spec [
	<baseline>
	spec for: #'common' do: [
		spec
			baseline: 'GToolkitVirtualMachine' with: [
				spec repository: 'github://feenkcom/gtoolkit-vm-bindings:v0.6.51/src' ].
		spec
			baseline: 'GToolkitClipboard' with: [
				spec repository: 'github://feenkcom/gtoolkit-clipboard:v0.8.82/src' ].
		spec
			baseline: 'GToolkitDebugger' with: [
				spec repository: 'github://feenkcom/gtoolkit-debugger:v0.9.451/src' ].
		spec
			baseline: 'GToolkitFileBrowser' with: [
				spec repository: 'github://feenkcom/gtoolkit-filebrowser:v0.7.446/src' ].
		spec
			baseline: 'GToolkitReleaser' with: [
				spec repository: 'github://feenkcom/gtoolkit-releaser:v0.8.424/src' ].
		spec
			baseline: 'GToolkitConstrainer' with: [
				spec repository: 'github://feenkcom/gtoolkit-constrainer:v0.8.24/src' ].
		spec
			baseline: 'GToolkit4Pharo' with: [
				spec repository: 'github://feenkcom/gt4pharo:v0.7.442/src' ].
		spec
			baseline: 'GToolkit4XMLSupport' with: [
				spec repository: 'github://feenkcom/gt4xmlsupport:v0.8.37/src' ].
		spec
			baseline: 'GToolkit4Changes' with: [
				spec repository: 'github://feenkcom/gt4changes:v0.7.263/src' ].
		spec
			baseline: 'GToolkit4Git' with: [
				spec repository: 'github://feenkcom/gt4git:v0.9.254/src' ].
		spec
			baseline: 'GToolkit4GraphQL' with: [
				spec repository: 'github://feenkcom/gt4graphql:v0.7.561/src' ].
		spec
			baseline: 'GToolkitCoder' with: [
				spec repository: 'github://feenkcom/gtoolkit-coder:v0.9.355/src' ].
		spec
			baseline: 'GToolkitVisualizerPhlow' with: [
				spec repository: 'github://feenkcom/gtoolkit-visualizer:v0.9.498/src' ].
		spec
			baseline: 'GToolkitPager' with: [
				spec repository: 'github://feenkcom/gtoolkit-pager:v0.9.300/src' ].
		spec
			baseline: 'GToolkitPagerIntegration' with: [
				spec repository: 'github://feenkcom/gtoolkit-pager:v0.9.300/src' ].
		spec
			baseline: 'GToolkitSpotter' with: [
				spec repository: 'github://feenkcom/gtoolkit-spotter:v0.9.251/src' ].
		spec
			baseline: 'GToolkitNotifications' with: [
				spec repository: 'github://feenkcom/gtoolkit-notifications:v0.7.249/src' ].
		spec
			baseline: 'GToolkitNotificationsExamples' with: [
				spec repository: 'github://feenkcom/gtoolkit-notifications:v0.7.249/src' ].
		spec
			baseline: 'XdocClient' with: [
				spec repository: 'github://feenkcom/xdoc:v0.9.112/src' ].
		spec
			baseline: 'LepiterEngine' with: [
				spec repository: 'github://feenkcom/lepiter:v0.7.552/src' ].
		spec
			baseline: 'GToolkitExamplesJUnit' with: [
				spec repository: 'github://feenkcom/gtoolkit-examples:v0.8.168/src' ].

		spec package: 'GToolkit-Monitor' with: [
			spec requires: #(#LepiterEngine #GToolkitVisualizerPhlow) ].
		spec package: 'GToolkit-Profiler' with: [
			spec requires: #(#LepiterEngine #GToolkitVisualizerPhlow #GToolkitNotifications) ].
		spec package: 'GToolkit-SceneDriller' with: [
			spec requires: #(#GToolkitVisualizerPhlow #GToolkitPager) ].
		spec package: 'GToolkit-Setup' with: [
			spec requires: #(#GToolkitReleaser #GToolkitDebugger #LepiterEngine) ].
		spec package: 'GToolkit-DependencyAnalyzer'.
		spec package: 'GToolkit-Constraints' with: [
			spec requires: #(#GToolkitConstrainer #'GToolkit-DependencyAnalyzer' #LepiterEngine #GToolkit4Git) ].
		spec package: 'GToolkit-WorldPreviewer' with: [
			spec requires: #(#GToolkitPager) ].
		spec package: 'GToolkit-World' with: [
			spec requires: #(#'GToolkit-SceneDriller' #GToolkitFileBrowser #LepiterEngine #GToolkit4Git #'GToolkit-Monitor' #GToolkitReleaser #XdocClient #GToolkitNotifications #GToolkitNotificationsExamples #GToolkit4Changes #'GToolkit-WorldPreviewer') ].
		spec package: 'GToolkit-Docs' with: [
			spec requires: #(#GToolkitCoder #'GToolkit-World') ].
		spec package: 'GToolkit-World-ApplicationIcon' with: [
			spec requires: #(#GToolkitPager) ].
		spec package: 'GToolkit-Extensions' with: [
			spec requires: #(#GToolkitCoder #GToolkit4Pharo #GToolkitSpotter #GToolkitVirtualMachine #GToolkitClipboard #GToolkitDebugger #GToolkitFileBrowser #GToolkitConstrainer #GToolkit4Git #GToolkitVisualizerPhlow #GToolkitReleaser #GToolkit4XMLSupport #'GToolkit-DependencyAnalyzer' #'GToolkit-Docs' #'GToolkit-Monitor' #'GToolkit-Profiler' #'GToolkit-Constraints' #'GToolkit-SceneDriller' #'GToolkit-World' #'GToolkit-Setup' #GToolkit4GraphQL #'GToolkit-WorldPreviewer' #GToolkitExamplesJUnit) ].
		spec package: 'GToolkit-LLMExtensions' with: [
			spec requires: #(#GToolkitCoder #GToolkit4Pharo #GToolkitSpotter #GToolkitVirtualMachine #GToolkitClipboard #GToolkitDebugger #GToolkitFileBrowser #GToolkitConstrainer #GToolkit4Git #GToolkitVisualizerPhlow #GToolkitReleaser #GToolkit4XMLSupport #'GToolkit-DependencyAnalyzer' #'GToolkit-Docs' #'GToolkit-Monitor' #'GToolkit-Profiler' #'GToolkit-Constraints' #'GToolkit-SceneDriller' #'GToolkit-World' #'GToolkit-Setup' #GToolkit4GraphQL #'GToolkit-WorldPreviewer') ].
		spec package: 'GtIdentity'.
		spec package: 'GtDependencyExample-Used'.
		spec package: 'GtDependencyExample-Forbidden'.
		spec package: 'GtDependencyExample-Undeclared'.
		spec package: 'GtDependencyExample-Unused'.
		spec package: 'GtDependencyExample-Subject' with: [
			spec requires: #(#'GtDependencyExample-Used' #'GtDependencyExample-Forbidden') ].
	]
]
