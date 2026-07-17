# ============================================================================
# GB.Unifi Framework
# ============================================================================
#
# File.............: GBConfiguration.ps1
# Description......: Framework Configuration Model
# Author...........: Grupo Brandão - Tecnologia da Informação
# Module...........: GB.Unifi
# Version..........: 1.0.0
#
# ----------------------------------------------------------------------------
#
# Represents the complete Framework configuration loaded during
# bootstrap initialization.
#
# This class is the single source of configuration used by every
# Framework component.
#
# ============================================================================
# Copyright (c) Grupo Brandão
# ============================================================================

class GBConfiguration {

    # ========================================================================
    # Framework
    # ========================================================================

    [string]$Environment

    [datetime]$LoadedAt

    [string]$ConfigurationFile

    # ========================================================================
    # Settings
    # ========================================================================

    [hashtable]$Application

    [hashtable]$Logging

    [hashtable]$Api

    [hashtable]$Discovery

    [hashtable]$Reports

    # ========================================================================
    # Resources
    # ========================================================================

    [hashtable]$Headers

    [hashtable]$Profiles

    [hashtable]$ApiMap

    [hashtable]$Errors

    [hashtable]$Messages

    [hashtable]$Localization

    [hashtable]$Schemas

    # ========================================================================
    # Constructor
    # ========================================================================

    GBConfiguration() {

        $this.Environment       = "Production"

        $this.LoadedAt          = Get-Date

        $this.ConfigurationFile = ""

        $this.Application  = @{}

        $this.Logging      = @{}

        $this.Api          = @{}

        $this.Discovery    = @{}

        $this.Reports      = @{}

        $this.Headers      = @{}

        $this.Profiles     = @{}

        $this.ApiMap       = @{}

        $this.Errors       = @{}

        $this.Messages     = @{}

        $this.Localization = @{}

        $this.Schemas      = @{}

    }

    # ========================================================================
    # Methods
    # ========================================================================

    [void] Clear() {

        $this.Application.Clear()

        $this.Logging.Clear()

        $this.Api.Clear()

        $this.Discovery.Clear()

        $this.Reports.Clear()

        $this.Headers.Clear()

        $this.Profiles.Clear()

        $this.ApiMap.Clear()

        $this.Errors.Clear()

        $this.Messages.Clear()

        $this.Localization.Clear()

        $this.Schemas.Clear()

    }

    [string] ToString() {

        return "GBConfiguration [$($this.Environment)]"

    }

}