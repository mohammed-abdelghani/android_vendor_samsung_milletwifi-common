<!-- SPDX-License-Identifier: Apache-2.0 -->

# Security Policy — android_vendor_samsung_milletwifi-common

<a id="english"></a>
## English

## Reporting a vulnerability

Report suspected issues privately via a GitHub security advisory on this repository or through the maintainer's GitHub profile.

This repository contains generated skeleton files only; it ships no binaries in git. Security-relevant risks are limited to: committing proprietary binaries or secrets to the repository, and changing generated headers in ways that weaken build assertions.

## Scope notes

- Proprietary blob vulnerabilities belong to the blob providers (Samsung) and the device/common trees that list them.
- Build-time code execution risks in `setup-makefiles.sh`/`extract-files.sh` belong to the device tree repositories.

---

<a id="arabic"></a>

<div dir="rtl" lang="ar">

## العربية

## الإبلاغ عن ثغرة أمنية

أبلغ عن المشاكل المشتبه بها بشكل خاص عبر إشعار أمني (security advisory) على GitHub لهذا المستودع أو عبر ملف المشرف على GitHub.

يحتوي هذا المستودع على ملفات هياكل مولّدة فقط؛ ولا يشحن ثنائيات في git. تقتصر المخاطر الأمنية على: إيداع ثنائيات مملوكة أو أسرار في المستودع، وتغيير الترويسات المولّدة بما يُضعف تحققات البناء.

## ملاحظات النطاق

- ثغرات blobs المملوكة تتبع مورديها (‏Samsung) وأشجار الأجهزة/المشتركة التي تسردها.
- مخاطر تنفيذ الشيفرة وقت البناء في `setup-makefiles.sh`/`extract-files.sh` تتبع مستودعات شجرة الجهاز.

</div>
