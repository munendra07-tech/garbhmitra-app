# Telangana Anganwadi centre list: where it comes from

- File in the app: `assets/data/telangana_anganwadi_centres.json` (about 1 MB), made by
  `python -I tool/make_telangana_centres.py <csv> 2026-08`.
- Source: Telangana Women Development and Child Welfare Department, dataset "Number of Pregnant &
  Lactating Women enrolled in Anganwadi centre" on Open Data Telangana
  (https://data.telangana.gov.in/dataset/telangana-women-and-child-development-number-pregnant-lactating-women-enrolled-anganwadi),
  monthly file for August 2026, downloaded by the owner on 13 Nov 2026 (the portal shows a CAPTCHA, so the
  assistant could not download it). Licence shown on the dataset page: **Government Open Data License - India**
  (attribution required; the finder always shows the source line).
- Kept: district, ICDS project, sector, centre name and centre code (35,781 centres, 33 districts, 149
  projects, 1,429 sectors). NOT kept: the counts of pregnant and lactating women per centre.
- The raw CSV stays in `data_downloads/` (ignored by Git).
- Limits: no coordinates (the AIKosh "Geolocation" dataset has them but needs a login), so there are no
  distances; the list is centres that reported in one month, so it may be out of date or incomplete.
- To refresh: download a newer monthly CSV, run the script, run the tests.
- Andhra Pradesh: no centre list with a usable licence (AIKosh AP dataset: licence NA, restricted).
