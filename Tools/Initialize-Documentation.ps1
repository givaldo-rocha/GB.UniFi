#Requires -Version 5.1

<#
    .SYNOPSIS
        Initializes the GB.Unifi documentation structure.

    .DESCRIPTION
        Creates and maintains the documentation hierarchy of the GB.Unifi project.

        This tool is responsible for:

            • Creating the documentation directory structure.
            • Renaming legacy documentation files.
            • Moving documents to their proper locations.
            • Creating missing documentation placeholders.
            • Creating README files for documentation folders.
            • Initializing future tooling placeholders.
            • Validating the final documentation layout.

        The script is idempotent and can be executed multiple times safely.

    .NOTES
        Project : GB.Unifi
        Layer   : Tools
        Tool    : Initialize-Documentation.ps1
        Version : 0.1.0
        Author  : Grupo Brandão

#>

Set-StrictMode -Version Latest

$ErrorActionPreference = 'Stop'

$PSDefaultParameterValues['*:ErrorAction'] = 'Stop'

#region Console

function Write-GBMessage {
    <#
        .SYNOPSIS
            Writes a formatted message to the console.

    #>

    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Message,

        [ValidateSet(
            'Info',
            'Success',
            'Warning',
            'Error'
        )]
        [string]$Level = 'Info'
    )

    [string]$messagePrefix = ''
    [string]$foregroundColor = 'White'

    switch ($Level) {

        'Info' {

            $messagePrefix = '[INFO ]'
            $foregroundColor = 'Cyan'

        }

        'Success' {

            $messagePrefix = '[ OK  ]'
            $foregroundColor = 'Green'

        }

        'Warning' {

            $messagePrefix = '[WARN ]'
            $foregroundColor = 'Yellow'

            $Script:Statistics.Warnings++

        }

        'Error' {

            $messagePrefix = '[ERROR]'
            $foregroundColor = 'Red'

            $Script:Statistics.Errors++

        }

    }

    Write-Host `
        "$messagePrefix $Message" `
        -ForegroundColor $foregroundColor

}

<#
    Future console helpers:

        Write-GBBanner
        Write-GBSeparator
        Write-GBProgress
        Write-GBHeader
#>

#endregion Console

#region File System

function Test-GBDirectory {

    <#
        .SYNOPSIS
            Tests whether a directory exists.
    #>

    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    return (
        Test-Path `
            -LiteralPath $Path `
            -PathType Container
    )

}

function New-GBDirectory {

    <#
        .SYNOPSIS
            Creates a directory if it does not exist.
    #>

    [CmdletBinding(
        SupportsShouldProcess = $true
    )]
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    if (Test-GBDirectory -Path $Path) {

        Write-GBMessage `
            -Level Info `
            -Message "Directory already exists: $Path"

        return
    }

    if ($PSCmdlet.ShouldProcess($Path, 'Create directory')) {

        New-Item `
            -ItemType Directory `
            -Path $Path `
            -Force | Out-Null

        $Script:Statistics.DirectoriesCreated++

        Write-GBMessage `
            -Level Success `
            -Message "Directory created: $Path"

    }

}

#endregion File System

#region Rename Documents

function Rename-GBDocument {

    <#
        .SYNOPSIS
            Renames a documentation file.

        .DESCRIPTION
            Renames a documentation file when the source exists
            and the destination does not already exist.

            The operation is idempotent.
    #>

    [CmdletBinding(
        SupportsShouldProcess = $true
    )]
    [OutputType([void])]
    param(

        [Parameter(Mandatory)]
        [string]$Source,

        [Parameter(Mandatory)]
        [string]$Destination

    )

    #region Validation

    if (-not (Test-Path `
        -LiteralPath $Source `
        -PathType Leaf)) {

        Write-GBMessage `
            -Level Info `
            -Message "Source file not found: $Source"

        $Script:Statistics.FilesSkipped++

        return

    }

    if (Test-Path `
        -LiteralPath $Destination `
        -PathType Leaf) {

        Write-GBMessage `
            -Level Info `
            -Message "Destination file already exists: $Destination"

        $Script:Statistics.FilesSkipped++

        return

    }

    #endregion Validation

    #region Preparation

    $destinationFileName = Split-Path `
        -Path $Destination `
        -Leaf

    $renamed = $false

    #endregion Preparation

    #region Execution

    if ($PSCmdlet.ShouldProcess(
            $Destination,
            'Rename documentation file'
        )) {

        Rename-Item `
            -LiteralPath $Source `
            -NewName $destinationFileName

        $renamed = $true

    }

    #endregion Execution

    #region Statistics

    if ($renamed) {

        $Script:Statistics.FilesRenamed++

    }

    #endregion Statistics

    #region Logging

    if ($renamed) {

        Write-GBMessage `
            -Level Success `
            -Message (
                "Renamed file: '{0}' -> '{1}'" -f
                (Split-Path -Path $Source -Leaf),
                $destinationFileName
            )

    }

    #endregion Logging

}

#endregion Rename Documents

#region Move Documents

function Move-GBDocument {

    <#
        .SYNOPSIS
            Moves a documentation file.

        .DESCRIPTION
            Moves a documentation file to its destination folder.

            The operation is idempotent and can be executed
            multiple times safely.
    #>

    [CmdletBinding(
        SupportsShouldProcess = $true
    )]
    [OutputType([void])]

    param(
        [Parameter(Mandatory)]
        [string]$Source,

        [Parameter(Mandatory)]
        [string]$Destination
    )

    #region Validation

    if (-not (Test-Path `
        -LiteralPath $Source `
        -PathType Leaf)) {

        Write-GBMessage `
            -Level Info `
            -Message "Source file not found: $Source"

        $Script:Statistics.FilesSkipped++

        return

    }

    if (Test-Path `
        -LiteralPath $Destination `
        -PathType Leaf) {

        Write-GBMessage `
            -Level Info `
            -Message "Destination file already exists: $Destination"

        $Script:Statistics.FilesSkipped++

        return

    }

    #endregion Validation

    #region Preparation

    $destinationDirectory = Split-Path `
        -Path $Destination `
        -Parent

    #endregion Preparation

    #region Execution

    $moved = $false

    if ($PSCmdlet.ShouldProcess(
            $Destination,
            'Move documentation document'
        )) {

        if (-not (Test-Path `
            -LiteralPath $destinationDirectory `
            -PathType Container)) {

            New-Item `
                -ItemType Directory `
                -Path $destinationDirectory `
                -Force | Out-Null

        }

        Move-Item `
            -LiteralPath $Source `
            -Destination $Destination

        $moved = $true

    }

    #endregion Execution

    #region Statistics

    if ($moved) {

        $Script:Statistics.FilesMoved++

    }

    #endregion Statistics

    #region Logging

    if ($moved) {

        Write-GBMessage `
            -Level Success `
            -Message (
                "Moved file: '{0}' -> '{1}'" -f
                (Split-Path -Path $Source -Leaf),
                $destinationDirectory
            )

    }

    #endregion Logging

}

#endregion Move Documents

#region Create Documents

function New-GBDocument {

    <#
        .SYNOPSIS
            Creates a documentation placeholder.

        .DESCRIPTION
            Creates a new Markdown documentation file when it
            does not already exist.

            The operation is idempotent.
    #>

    [CmdletBinding(
        SupportsShouldProcess = $true
    )]
    [OutputType([void])]
    param(

        [Parameter(Mandatory)]
        [string]$Path,

        [string]$Title
    )

    #region Validation

    if (Test-Path `
        -LiteralPath $Path `
        -PathType Leaf) {

        Write-GBMessage `
            -Level Info `
            -Message "Document already exists: $Path"

        $Script:Statistics.FilesSkipped++

        return

    }

    #endregion Validation

    #region Preparation

    $targetDirectory = Split-Path `
        -Path $Path `
        -Parent

    if ([string]::IsNullOrWhiteSpace($Title)) {

        $Title = [System.IO.Path]::GetFileNameWithoutExtension($Path)

    }

    $documentContent = @(
        "# $Title"
        ''
        '> Documentation under development.'
        ''
    )

    #endregion Preparation

    #region Execution

    if ($PSCmdlet.ShouldProcess($Path, 'Create documentation placeholder')) {

        if (-not (Test-Path `
            -LiteralPath $targetDirectory `
            -PathType Container)) {

            New-Item `
                -ItemType Directory `
                -Path $targetDirectory `
                -Force | Out-Null

        }

        $documentContent | Set-Content `
            -LiteralPath $Path `
            -Encoding utf8

        #region Statistics

        $Script:Statistics.FilesCreated++

        #endregion Statistics

        #region Logging

        Write-GBMessage `
            -Level Success `
            -Message (
                "Document created: '{0}'" -f
                (Split-Path -Path $Path -Leaf)
            )

        #endregion Logging
    }

    #endregion Execution

}

#endregion Create Documents

#region Configuration

$Script:ProjectRoot = Split-Path -Parent $PSScriptRoot

$Script:DocsRoot = Join-Path $Script:ProjectRoot 'Docs'

$Script:ToolsRoot = Join-Path $Script:ProjectRoot 'Tools'

$Script:Statistics = [GBToolStatistics]::new()

$Script:Encoding = [System.Text.UTF8Encoding]::new($false)

$Script:NewLine = [Environment]::NewLine

$Script:ReadmeName = 'README.md'

$Script:Directories = @(
    'Architecture'
    'Development'
    'Standards'
    'ADR'
    'Images'
    'Templates'
)

    #region Configuration - Rename Documents

    $Script:RenameMap = @(
        @{
            Source      = 'API.md'
            Destination = 'Api.md'
        },
        @{
            Source      = 'ARCHITECTURE.md'
            Destination = 'Architecture.md'
        },
        @{
            Source      = 'HTTP-CLIENT-ARCHITECTURE.md'
            Destination = 'HttpClientEngine.md'
        },
        @{
            Source      = 'Roadmap_Versao_1.0.md'
            Destination = 'Roadmap.md'
        }
    )

    #endregion Configuration - Rename Documents

    #region Configuration - Move Documents

    $Script:MoveMap = @(
        @{
            File   = 'Architecture.md'
            Folder = 'Architecture'
        },
        @{
            File   = 'ConfigurationEngine.md'
            Folder = 'Architecture'
        },
        @{
            File   = 'AuthenticationEngine.md'
            Folder = 'Architecture'
        },
        @{
            File   = 'HttpClientEngine.md'
            Folder = 'Architecture'
        },
        @{
            File   = 'SystemService.md'
            Folder = 'Architecture'
        },
        @{
            File   = 'CodingStandard.md'
            Folder = 'Standards'
        },
        @{
            File   = 'NamingConvention.md'
            Folder = 'Standards'
        },
        @{
            File   = 'Api.md'
            Folder = 'Development'
        },
        @{
            File   = 'Roadmap.md'
            Folder = 'Development'
        }
    )

    #endregion Configuration - Move Documents

    #region Configuration - Create Documents

    $Script:Documents = @(
        @{
            Folder = 'Architecture'
            File   = 'ProviderArchitecture.md'
        },
        @{
            Folder = 'Architecture'
            File   = 'RestEngine.md'
        },
        @{
            Folder = 'Standards'
            File   = 'BranchingStrategy.md'
        },
        @{
            Folder = 'Standards'
            File   = 'LoggingStandard.md'
        },
        @{
            Folder = 'Standards'
            File   = 'Versioning.md'
        },
        @{
            Folder = 'Development'
            File   = 'DevelopmentWorkflow.md'
        },
        @{
            Folder = 'Development'
            File   = 'Milestones.md'
        },
        @{
            Folder = 'Development'
            File   = 'ReleasePlan.md'
        },
        @{
            Folder = 'ADR'
            File   = 'ADR-0001-ConfigurationEngine.md'
        },
        @{
            Folder = 'ADR'
            File   = 'ADR-0002-HttpClientSingleton.md'
        },
        @{
            Folder = 'ADR'
            File   = 'ADR-0003-ProviderAbstraction.md'
        },
        @{
            Folder = ''
            File   = 'Security.md'
        },
        @{
            Folder = ''
            File   = 'Contributing.md'
        },
        @{
            Folder = ''
            File   = 'Changelog.md'
        }
    )

    #endregion Configuration - Create Documents

    #region Configuration - Initialize Tools

        $Script:ToolFiles = @(

            'Initialize-Repository.ps1',
            'Generate-Changelog.ps1',
            'Publish-Module.ps1',
            'Update-Version.ps1',

            $Script:ReadmeName

        )

    #endregion Configuration - Initialize Tools


#endregion Configuration

#region Directory Initialization

function Initialize-GBDirectories {

    <#
        .SYNOPSIS
            Creates the documentation directory structure.

    #>

    [CmdletBinding()]
    [OutputType([void])]
    param()

    Write-GBMessage `
        -Level Info `
        -Message 'Initializing documentation directories...'

    Write-Host

    foreach ($directoryName in $Script:Directories) {

        $targetDirectory = Join-Path `
            -Path $Script:DocsRoot `
            -ChildPath $directoryName

        New-GBDirectory `
            -Path $targetDirectory

    }

    Write-Host

}

#endregion Directory Initialization

#region Initialize Rename Documents

function Initialize-GBRenameDocuments {

    <#
        .SYNOPSIS
            Renames legacy documentation files.

        .DESCRIPTION
            Processes all rename operations defined in the
            RenameMap configuration.

            Each operation is delegated to Rename-GBDocument.
    #>

    [CmdletBinding()]
    [OutputType([void])]
    param()

    #region Processing

    Write-GBMessage `
        -Level Info `
        -Message 'Renaming documentation files...'

    Write-Host

    foreach ($renameItem in $Script:RenameMap) {

        $sourceFile = Join-Path `
            -Path $Script:DocsRoot `
            -ChildPath $renameItem.Source

        $destinationFile = Join-Path `
            -Path $Script:DocsRoot `
            -ChildPath $renameItem.Destination

        Rename-GBDocument `
            -Source $sourceFile `
            -Destination $destinationFile

    }

    Write-Host

    #endregion Processing

}

#endregion Initialize Rename Documents

#region Initialize Move Documents

function Initialize-GBMoveDocuments {

    <#
        .SYNOPSIS
            Moves documentation files.

        .DESCRIPTION
            Processes all document move operations defined in the
            MoveMap configuration.

            Each operation is delegated to Move-GBDocument.
    #>

    [CmdletBinding()]
    [OutputType([void])]
    param()

    #region Processing

    Write-GBMessage `
        -Level Info `
        -Message 'Moving documentation files...'

    Write-Host

    foreach ($moveItem in $Script:MoveMap) {

        $sourceFile = Join-Path `
            -Path $Script:DocsRoot `
            -ChildPath $moveItem.File

        $destinationFile = Join-Path `
            -Path (Join-Path `
                -Path $Script:DocsRoot `
                -ChildPath $moveItem.Folder) `
            -ChildPath $moveItem.File

        Move-GBDocument `
            -Source $sourceFile `
            -Destination $destinationFile

    }

    Write-Host

    #endregion Processing

}

#endregion Initialize Move Documents

#region Initialize Create Documents

function Initialize-GBDocuments {

    <#
        .SYNOPSIS
            Creates documentation placeholders.

        .DESCRIPTION
            Creates all documentation placeholders defined in the
            Documents configuration.

            Existing documents are skipped.
    #>

    [CmdletBinding()]
    [OutputType([void])]
    param()

    #region Processing

    Write-GBMessage `
        -Level Info `
        -Message 'Creating documentation placeholders...'

    Write-Host

    foreach ($document in $Script:Documents) {

        if ([string]::IsNullOrWhiteSpace($document.Folder)) {

            $documentPath = Join-Path `
                -Path $Script:DocsRoot `
                -ChildPath $document.File

        }
        else {

            $documentPath = Join-Path `
                -Path (Join-Path `
                    -Path $Script:DocsRoot `
                    -ChildPath $document.Folder) `
                -ChildPath $document.File

        }

        $title = [System.IO.Path]::GetFileNameWithoutExtension(
            $document.File
        )

        New-GBDocument `
            -Path $documentPath `
            -Title $title

    }

    Write-Host

    #endregion Processing

}

#endregion Initialize Create Documents

#region Initialize Tools

function Initialize-GBTools {

    <#
        .SYNOPSIS
            Initializes future tooling placeholders.

        .DESCRIPTION
            Creates placeholder files for future automation tools.

            Existing files are skipped.
    #>

    [CmdletBinding(
        SupportsShouldProcess = $true
    )]
    [OutputType([void])]
    param()

    #region Processing

    Write-GBMessage `
        -Level Info `
        -Message 'Initializing tool placeholders...'

    Write-Host

    foreach ($toolFile in $Script:ToolFiles) {

        $toolPath = Join-Path `
            -Path $Script:ToolsRoot `
            -ChildPath $toolFile

        if (Test-Path `
            -LiteralPath $toolPath `
            -PathType Leaf) {

            Write-GBMessage `
                -Level Info `
                -Message "Tool already exists: $toolFile"

            $Script:Statistics.FilesSkipped++

            continue

        }

        if ($PSCmdlet.ShouldProcess(
                $toolPath,
                'Create tool placeholder'
            )) {

            Set-Content `
                -LiteralPath $toolPath `
                -Value '' `
                -Encoding UTF8

            $Script:Statistics.FilesCreated++

            Write-GBMessage `
                -Level Success `
                -Message "Tool created: $toolFile"

        }
    }

    Write-Host

    #endregion Processing

}

#endregion Initialize Tools

#region Validation

function Test-GBDocumentation {

    <#
        .SYNOPSIS
            Validates the documentation structure.
    #>

    [CmdletBinding()]
    [OutputType([void])]
    param()

    #region Processing

    Write-GBMessage `
        -Level Info `
        -Message 'Validating documentation structure...'

    Write-Host

    foreach ($directoryName in $Script:Directories) {

        $directory = Join-Path `
            -Path $Script:DocsRoot `
            -ChildPath $directoryName

        if (-not (Test-GBDirectory -Path $directory)) {

            Write-GBMessage `
                -Level Warning `
                -Message "Missing directory: $directory"

        }

    }

    Write-Host

    #endregion Processing

}

#endregion Validation

#region Summary

function Show-GBSummary {

    <#
        .SYNOPSIS
            Displays the execution summary.
    #>

    [CmdletBinding()]
    [OutputType([void])]
    param()

    #region Processing

    $Script:Statistics.Complete()

    Write-Host

    Write-GBMessage `
        -Level Success `
        -Message 'Documentation initialization completed.'

    Write-Host

    Write-Host ($Script:Statistics.GetSummary())

    Write-Host

    #endregion Processing

}

#endregion Summary

#region Main

try {

    Write-Host

    Write-GBMessage `
        -Level Info `
        -Message 'GB.Unifi Documentation Bootstrap'

    Write-Host

    Initialize-GBDirectories

    Initialize-GBRenameDocuments

    Initialize-GBMoveDocuments

    Initialize-GBDocuments

    Initialize-GBTools

    Test-GBDocumentation

    Show-GBSummary

}
catch {

    Write-Error $_

    exit 1

}

#endregion Main