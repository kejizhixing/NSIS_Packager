Name "nsDialogs Example"
OutFile "nsDialogs Example.exe"
Caption "$(^Name)"

Unicode True
XPStyle on
RequestExecutionLevel user

!include nsDialogs.nsh

LicenseText "All the action takes place on the next page..." "Start"
SubCaption 0 ": Ready?"

Page custom nsDialogsPage

Var BUTTON


Function nsDialogsPage
	nsDialogs::Create 1018
	Pop $0

	GetFunctionAddress $0 OnBack
	nsDialogs::OnBack $0

	${NSD_CreateButton} 0 0 100% 12u Test
	Pop $BUTTON
	GetFunctionAddress $0 OnClick
	nsDialogs::OnClick $BUTTON $0

	nsDialogs::Show
FunctionEnd

Section "${PRODUCT_NAME}" Se1

SectionEnd

