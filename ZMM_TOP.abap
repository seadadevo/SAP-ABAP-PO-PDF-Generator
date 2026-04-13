*&---------------------------------------------------------------------*
*& Include ZMM_TOP
*&---------------------------------------------------------------------*
TABLES: EKKO, EKPO , LFA1, MAKT.

" Date Variables
DATA: lv_last_day  TYPE sy-datum,
      lv_first_day TYPE sy-datum.

" inputs
SELECT-OPTIONS: s_date FOR ekko-aedat.
SELECT-OPTIONS: s_ebeln FOR ekko-ebeln.
SELECT-OPTIONS: s_lifnr FOR LFA1-lifnr.

TYPE-POOLs: slis.

DATA: it_fieldcat TYPE slis_t_fieldcat_alv,
      wa_fieldcat TYPE slis_fieldcat_alv.

TYPES: BEGIN OF ty_header,
   ebeln TYPE ekko-ebeln,
   lifnr TYPE ekko-lifnr,
   name1 TYPE LFA1-name1,
   ITEM_COUNT TYPE i,
   TOTAL_QTY TYPE ekpo-menge,
   chkbox TYPE c LENGTH 1,
   comment TYPE c LENGTH 100,
   cell_color TYPE slis_t_specialcol_alv,
  END OF ty_header.
" e~ebeln , e~ebelp, e~matnr, m~maktx, e~menge
TYPES: BEGIN OF ty_item,
  ebeln TYPE EKPO-ebeln,
  ebelp TYPE EKPO-ebelp,
  matnr TYPE EKPO-matnr,
  maktx TYPE MAKT-maktx,
  menge TYPE EKPO-menge,
  END OF ty_item.


DATA: it_header TYPE TABLE OF ty_header,
      it_item TYPE TABLE OF ty_item.

DATA: gs_header TYPE ty_header,
      gs_item TYPE ty_item.

" After Clicking
 DATA: it_item_filtered TYPE TABLE OF ty_item.

 " For Colors
 DATA: is_layout TYPE slis_layout_alv.
DATA: ls_color TYPE slis_specialcol_alv.


" For commnets and checkbox
DATA: ref_grid TYPE REF TO cl_gui_alv_grid.


" For Custom table data
DATA: lt_ztable TYPE TABLE OF zmm_po_data,
          ls_ztable TYPE zmm_po_data.