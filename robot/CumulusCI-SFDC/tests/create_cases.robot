*** Settings ***

Resource        cumulusci/robotframework/Salesforce.robot
Library         cumulusci.robotframework.PageObjects

Suite Setup     Open Test Browser
Suite Teardown  Delete Records and Close Browser


*** Test Cases ***
Create Case Via API
    [Tags]    TC01_Case
    ${subject}=          Get fake data    sentence
    ${status}=           Set Variable     New
    ${origin}=           Set Variable     Phone

    ${case_id}=          Salesforce Insert    Case
    ...                  Subject=${subject}
    ...                  Status=${status}
    ...                  Origin=${origin}

    &{case}=             Salesforce Get    Case    ${case_id}
    Validate Case        ${case_id}    ${subject}    ${status}    ${origin}

Create Case Via UI
    [Tags]    TC02_Case
    ${subject}=          Get fake data    sentence
    ${status}=           Set Variable     New
    ${origin}=           Set Variable     Phone

    Go to page           Home    Case
    Wait Until Page Contains Element        //a[@title="New"]
    Click Element                           //a[@title="New"]

    Click Element       //button[@aria-label="Case Origin"]
    Click Element       //span[@title="Phone"]

    Populate Field       Status     ${status}


    Populate Field       Subject    ${subject}
    Click Element        //button[@name="SaveEdit"]

    Wait Until Location Contains    /lightning/r/Case/

    ${case_id}=          Get Current Record Id
    Store Session Record    Case    ${case_id}
    Validate Case        ${case_id}    ${subject}    ${status}    ${origin}


*** Keywords ***

Validate Case
    [Arguments]    ${case_id}    ${subject}    ${status}    ${origin}

    Go To Page    Detail    Case    ${case_id}

    Wait Until Page Contains Element    //a[@data-label="Details"]    20s
    Click Element    //a[@data-label="Details"]

    Wait Until Page Contains    Subject
    Wait Until Page Contains    ${subject}
    Page Should Contain    ${status}
    Page Should Contain    ${origin}

    &{case}=    Salesforce Get    Case    ${case_id}
    Should Be Equal    ${subject}    ${case}[Subject]
    Should Be Equal    ${status}     ${case}[Status]
    Should Be Equal    ${origin}     ${case}[Origin]