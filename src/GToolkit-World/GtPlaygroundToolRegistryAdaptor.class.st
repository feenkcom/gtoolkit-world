"
I register the Glamorous Toolkit playground as the Pharo `workspace` tool in `Smalltalk tools`, see {{gtMethod:GtPlaygroundToolRegistryAdaptor class>>#registerToolsOn:}}. {{gtMethod:GtPlaygroundToolRegistryAdaptor class>>#open}} opens a {{gtClass:GtPlaygroundStencil}} in a new space, which is why I live in {{gtPackage:GToolkit-World}} and not in {{gtPackage:GToolkit-Inspector}}. My only user is `GtImageSetup class>>#registerTools`.
"
Class {
	#name : #GtPlaygroundToolRegistryAdaptor,
	#superclass : #Object,
	#category : #'GToolkit-World-Utilities'
}

{ #category : #testing }
GtPlaygroundToolRegistryAdaptor class >> isRegistered [
	<return: #Boolean>
	^ Smalltalk tools workspace = self
]

{ #category : #actions }
GtPlaygroundToolRegistryAdaptor class >> open [
	BlSpace new
		addChild: (GtPlaygroundStencil new create);
		title: 'Playground';
		show
]

{ #category : #'tools registry' }
GtPlaygroundToolRegistryAdaptor class >> register [
	<script>
	self registerToolsOn: Smalltalk tools
]

{ #category : #'tools registry' }
GtPlaygroundToolRegistryAdaptor class >> registerToolsOn: aToolRegistry [
	aToolRegistry register: self as: #workspace

]

{ #category : #icons }
GtPlaygroundToolRegistryAdaptor class >> taskbarIconName [
	"Answer the icon for the receiver in a task bar."

	^ #workspaceIcon
]

{ #category : #'taskbar-required' }
GtPlaygroundToolRegistryAdaptor class >> taskbarLabel [
	^ self title
]

{ #category : #accessing }
GtPlaygroundToolRegistryAdaptor class >> title [
	^ 'GT Playground'
]

{ #category : #'tools registry' }
GtPlaygroundToolRegistryAdaptor class >> unregister [
	<script>
	"StPlayground register"
]
