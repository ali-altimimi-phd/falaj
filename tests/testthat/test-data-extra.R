# Purpose: contract tests for the second and third falaj records, the Tanuf
#          recharge-dam series and the national dam register.

test_that("tanuf_q spans the same era as daris_q", {
  expect_equal(nrow(tanuf_q), 387L)
  expect_equal(min(tanuf_q$date), as.Date("1982-04-05"))
  expect_equal(max(tanuf_q$date), as.Date("2021-04-22"))
  expect_equal(min(tanuf_q$q_ls), 3)
  expect_equal(max(tanuf_q$q_ls), 670)
  expect_equal(unname(stats::median(tanuf_q$q_ls)), 32)
  expect_equal(tanuf_q$q_ls, tanuf_q$q_m3s * 1000)
  expect_false(any(duplicated(tanuf_q$date)))
  # it is a much smaller falaj than Daris
  expect_lt(stats::median(tanuf_q$q_ls), stats::median(daris_q$q_ls) / 5)
  # and the two records overlap almost entirely
  expect_lt(abs(as.numeric(min(tanuf_q$date) - min(daris_q$date))), 60)
})

test_that("tanuf_q carries gauging-method metadata", {
  expect_true("method" %in% names(tanuf_q))
  m <- table(tanuf_q$method, useNA = "no")
  expect_true(all(c("Falaj-.6", "Falaj-Float", "Manual") %in% names(m)))
  expect_equal(sum(is.na(tanuf_q$method)), 135L)
  # no other falaj record in the package reports method
  expect_false("method" %in% names(daris_q))
})

test_that("khatmain_q is short, recent and retains its known error", {
  expect_equal(nrow(khatmain_q), 49L)
  expect_equal(min(khatmain_q$date), as.Date("2015-01-29"))
  expect_equal(max(khatmain_q$date), as.Date("2020-05-21"))
  expect_equal(range(khatmain_q$q_ls), c(11, 936))
  expect_equal(unname(stats::median(khatmain_q$q_ls)), 138)
  # the source file's impossible 2502 C air temperature sits on a row with no
  # discharge, so it does not reach this dataset; what remains is plausible
  expect_equal(max(khatmain_q$air_temp, na.rm = TRUE), 42.1)
  expect_equal(sum(khatmain_q$air_temp > 60, na.rm = TRUE), 0L)
  expect_gt(min(khatmain_q$air_temp, na.rm = TRUE), 15)
})

test_that("tanuf_dam covers 1989-2021 and exceeds its own capacity", {
  expect_equal(nrow(tanuf_dam), 33L)
  expect_equal(range(tanuf_dam$year), c(1989L, 2021L))
  expect_equal(range(tanuf_dam$volume_mm3), c(0.009, 14.838))
  expect_equal(round(mean(tanuf_dam$volume_mm3), 2), 3.08)
  expect_equal(tanuf_dam$year, sort(tanuf_dam$year))
  # annual throughput greatly exceeds storage, so the dam cycles within a year
  cap <- dams$storage_mm3[dams$dam == "Wadi Tanuf"]
  expect_gt(mean(tanuf_dam$volume_mm3) / cap, 4)
})

test_that("dams register contains the Tanuf structure", {
  expect_equal(nrow(dams), 19L)
  tn <- dams[dams$dam == "Wadi Tanuf", ]
  expect_equal(nrow(tn), 1L)
  expect_equal(tn$storage_mm3, 0.60)
  expect_equal(tn$height_m, 17.0)
  expect_equal(tn$region, "Interior")
  # spillway rows carry no storage
  expect_true(any(is.na(dams$storage_mm3)))
})

test_that("all three falaj records share a common schema", {
  for (d in list(daris_q, tanuf_q, khatmain_q)) {
    expect_true(all(c("site_id", "date", "q_m3s", "q_ls") %in% names(d)))
    expect_s3_class(d$date, "Date")
    expect_true(all(d$q_ls > 0))
    expect_equal(d$q_ls, d$q_m3s * 1000)
  }
})
