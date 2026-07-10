<#
If you have an app that you want to verify in your environment that is on an iOS device you can run this script to provide device/app/version/lastsync info.
This uses the discovered app information for each device, to find the app retrieve the application name from there on one device and use in the $AppFilter
variable.
#>

#Replace the putappnamehere with the app name you found in the discovered apps area for a device.
$AppFilter = "contains(displayname, 'putappnamehere')"
#Define an export path for the CSV
$ExportPath = "C:\temp\AppVersionDeviceList.csv"

#Install module and connect to Graph
Install-Module Microsoft.Graph -Scope CurrentUser
Connect-MgGraph -Scopes "DeviceManagementManagedDevices.Read.All"

#This will retrieve the app you are looking for, it will collect all versions of the app present in the Intune tenant.
$TargetApps = Get-MgDeviceManagementDetectedApp -Filter "$appfilter" -all


$results = @()

#Goes through each of the apps
foreach ($app in $targetApps) {
    # Get devices for this app
    $appDevices = Get-MgDeviceManagementDetectedAppManagedDevice -DetectedAppId $app.Id -All
    
    foreach ($device in $appDevices) {
        # Match to full device info
        $fullDevice = $device | Where-Object { $_.Id -eq $device.Id }
        #Querying the Get-MgDeviceManagementManagedDevice was needed as the Get-MgDeviceManagementDetectedAppManagedDevice wasn't pulling it anymore as of July 6, 2026.
        $AdditionalDeviceDetails = Get-MgDeviceManagementManagedDevice -ManagedDeviceId $fullDevice.id
        
        $results += [PSCustomObject]@{
            DeviceName  = $AdditionalDeviceDetails.DeviceName
            UPN         = $AdditionalDeviceDetails.UserPrincipalName
            EnrollmentProfileName   = $AdditionalDeviceDetails.EnrollmentProfileName
            DeviceCategory  = $AdditionalDeviceDetails.DeviceCategoryDisplayName
            AppName     = $app.DisplayName
            AppVersion     = $app.Version
            OS          = $AdditionalDeviceDetails.OperatingSystem
            OSVersion   = $AdditionalDeviceDetails.OSVersion
            Model       = $AdditionalDeviceDetails.Model
            LastSync    = $AdditionalDeviceDetails.LastSyncDateTime
        }
    }
}
$results | Export-Csv -Path $ExportPath -NoTypeInformation
