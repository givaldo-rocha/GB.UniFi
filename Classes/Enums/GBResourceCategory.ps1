# ============================================================================
# GB.Unifi
# Enterprise UniFi Management Framework
# ----------------------------------------------------------------------------
#
# File...........: GBResourceCategory.ps1
# Layer..........: Classes\Enums
# Version........: 1.0.0
#
# Description
# -----------
#
# Defines the supported Framework resource categories.
#
# This enumeration is used by the Configuration Engine to identify
# the Resources subdirectory from which JSON resources are loaded.
#
# Supported Categories
# --------------------
#
# Api
# Defaults
# Errors
# Localization
# Messages
# Schemas
#
# ============================================================================

enum GBResourceCategory {

    Api

    Defaults

    Errors

    Localization

    Messages

    Schemas

    Templates

    Firewall

    VPN

    Discovery

    Reports

}