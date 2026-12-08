/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20200925 (64-bit version)
 * Copyright (c) 2000 - 2020 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of SSDT-HWFN.aml, Tue Dec  8 06:12:33 2026
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x000001C9 (457)
 *     Revision         0x02
 *     Checksum         0x5F
 *     OEM ID           "HACK"
 *     OEM Table ID     "HWFN"
 *     OEM Revision     0x00000001 (1)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20230628 (539166248)
 */
DefinitionBlock ("", "SSDT", 2, "HACK", "HWFN", 0x00000001)
{
    External (_SB_.PC00.LPCB.HWEC, DeviceObj)
    External (_SB_.PC00.LPCB.HWEC.XQ0A, MethodObj)    // 0 Arguments
    External (_SB_.PC00.LPCB.HWEC.XQ0B, MethodObj)    // 0 Arguments
    External (_SB_.PC00.LPCB.HWEC.XQ0D, MethodObj)    // 0 Arguments
    External (_SB_.PC00.LPCB.HWEC.XQ0E, MethodObj)    // 0 Arguments
    External (_SB_.PC00.LPCB.HWEC.XQ0F, MethodObj)    // 0 Arguments
    External (_SB_.PC00.LPCB.PS2K, DeviceObj)

    Scope (_SB.PC00.LPCB.HWEC)
    {
        Method (FNKY, 1, NotSerialized)
        {
            If (CondRefOf (\_SB.PC00.LPCB.PS2K))
            {
                Notify (\_SB.PC00.LPCB.PS2K, Arg0)
            }
        }

        Method (_Q0A, 0, NotSerialized)  // _Qxx: EC Query, xx=0x00-0xFF
        {
            If (_OSI ("Darwin"))
            {
                FNKY (0x0405)
            }
            Else
            {
                XQ0A ()
            }
        }

        Method (_Q0B, 0, NotSerialized)  // _Qxx: EC Query, xx=0x00-0xFF
        {
            If (_OSI ("Darwin"))
            {
                FNKY (0x0406)
            }
            Else
            {
                XQ0B ()
            }
        }

        Method (_Q0D, 0, NotSerialized)  // _Qxx: EC Query, xx=0x00-0xFF
        {
            If (_OSI ("Darwin"))
            {
                FNKY (0x0420)
            }
            Else
            {
                XQ0D ()
            }
        }

        Method (_Q0E, 0, NotSerialized)  // _Qxx: EC Query, xx=0x00-0xFF
        {
            If (_OSI ("Darwin"))
            {
                FNKY (0x042E)
            }
            Else
            {
                XQ0E ()
            }
        }

        Method (_Q0F, 0, NotSerialized)  // _Qxx: EC Query, xx=0x00-0xFF
        {
            If (_OSI ("Darwin"))
            {
                FNKY (0x0430)
            }
            Else
            {
                XQ0F ()
            }
        }
    }
}

