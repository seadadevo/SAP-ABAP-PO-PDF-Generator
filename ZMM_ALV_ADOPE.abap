*&---------------------------------------------------------------------*
*& Report ZMM_ALV_ADOPE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZMM_ALV_ADOPE.

INCLUDE ZMM_TOP.



INITIALIZATION.
  lv_last_day = sy-datum.
  lv_last_day+6(2) = '01'.
  lv_last_day = lv_last_day - 1.

  lv_first_day = lv_last_day.
  lv_first_day+6(2) = '01'.


  s_date-sign   = 'I'.
  s_date-option = 'BT'.
  s_date-low    = lv_first_day.
  s_date-high   = lv_last_day.
  APPEND s_date.


"******************************************************
" Validation Task
"******************************************************
AT SELECTION-SCREEN.
  IF s_ebeln is INITIAL AND s_lifnr is INITIAL.
    MESSAGE 'Please Enter At Least Vendor Or Po Number' TYPE 'E'.
  ENDIF.

START-OF-SELECTION.

PERFORM get_data.
PERFORM build_fieldcatalog.
PERFORM display_data.



INCLUDE ZMM_F01.
INCLUDE ZMM_F02.