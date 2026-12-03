Extension { #name : #BlSubTheme }

{ #category : #'*GToolkit-Extensions' }
BlSubTheme >> gtConstantsFor: aView [
	<gtView>
	constants ifNil: [ ^ aView empty ].
	^ aView columnedList
		title: 'Constants';
		items: [ constants associations ];
		column: 'Key' text: [ :each | each key gtDisplayString ];
		column: 'Value' text: [ :each | each value gtDisplayString ];
		send: [ :each | each value ]
]
