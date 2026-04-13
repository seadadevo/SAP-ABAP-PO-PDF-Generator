*&---------------------------------------------------------------------*
*& Include ZMM_F01
*&---------------------------------------------------------------------*

FORM get_data.
  SELECT k~ebeln  , k~lifnr , l~name1
    from EKKO AS k
    INNER JOIN lfa1 As l ON k~lifnr = l~lifnr
  INTO TABLE @DATA(lt_raw_header)
    WHERE k~ebeln IN @s_ebeln
          AND k~lifnr IN @s_lifnr
          AND k~aedat IN @s_date.

   IF lt_raw_header is INITIAL.
     MESSAGE 'No Data Found For Your Selection' TYPE 'S' DISPLAY LIKE 'E'.
     EXIT.
   ENDIF.

  MOVE-CORRESPONDING lt_raw_header TO it_header.

   SELECT e~ebeln , e~ebelp, e~matnr, m~maktx, e~menge
    FROM EKPO as e
     LEFT JOIN makt as m ON e~matnr = m~matnr
     FOR ALL ENTRIES IN @it_header
     WHERE e~ebeln = @it_header-ebeln
     INTO CORRESPONDING FIELDS OF TABLE @it_item.

   LOOP AT it_header ASSIGNING FIELD-SYMBOL(<fs_header>).
     <fs_header>-item_count = 0.
     <fs_header>-total_qty = 0.

     LOOP AT it_item ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE ebeln = <fs_header>-ebeln.
     <fs_header>-total_qty = <fs_header>-total_qty + <fs_item>-menge .
     <fs_header>-item_count = <fs_header>-item_count + 1 .
     ENDLOOP.

      CLEAR ls_color.
      ls_color-fieldname = 'TOTAL_QTY'.

      IF <fs_header>-total_qty <= 1000.
        ls_color-color-col = 6.
      ELSEIF  <fs_header>-total_qty > 1000 AND <fs_header>-total_qty <= 10000.
        ls_color-color-col = 3.
      ELSEIF  <fs_header>-total_qty > 10000.
        ls_color-color-col = 5.
      ENDIF.

      APPEND ls_color to <fs_header>-cell_color.

   ENDLOOP.


ENDFORM.



*--------------------------------------------------------*
* ---- Build FieldCatalog
*--------------------------------------------------------*

FORM build_fieldcatalog.

  REFRESH it_fieldcat.

  PERFORM add_column USING 'EBELN' 'Po Number'    ' '   ' '   'X'.
  PERFORM add_column USING 'LIFNR' 'Vendor No'   ' '    ' '   ' '.
  PERFORM add_column USING 'NAME1' 'Vendor Name'   ' '   ' '  ' '.
  PERFORM add_column USING 'ITEM_COUNT' 'Count Items'   ' '   ' '  ' '.
  PERFORM add_column USING 'TOTAL_QTY' 'Total Quantity'   ' '   ' '  ' '.

  PERFORM add_column USING 'CHKBOX' 'Select'   'X'    'X'  ' '.
  PERFORM add_column USING 'COMMENT' 'Comment'    'X'   ' '  ' '.

ENDFORM.

*--------------------------------------------------------*
* ---- display ALV
*--------------------------------------------------------*
FORM display_data.
  is_layout-coltab_fieldname = 'CELL_COLOR'.
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
   EXPORTING
     I_CALLBACK_PROGRAM                = sy-repid
     i_callback_user_command           = 'USER_COMMAND'
     i_callback_pf_status_set          = 'SET_PF_STATUS'
     IT_FIELDCAT                       = it_fieldcat
     is_layout                         = is_layout
    TABLES
      t_outtab                          = it_header
   EXCEPTIONS
     PROGRAM_ERROR                     = 1
     OTHERS                            = 2
            .
  IF sy-subrc <> 0.
  MESSAGE 'Error on display data' TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.

ENDFORM.


*--------------------------------------------------------*
* ---- Add Column
*--------------------------------------------------------*

FORM add_column USING
      p_field
      p_text
      p_edit TYPE c
      p_checkbox TYPE c
      p_hotspot TYPE c.

  CLEAR wa_fieldcat.
  wa_fieldcat-fieldname = p_field.
  wa_fieldcat-seltext_m = p_text.
  wa_fieldcat-edit = p_edit.
  wa_fieldcat-checkbox = p_checkbox.
  wa_fieldcat-hotspot = p_hotspot.

  APPEND wa_fieldcat to it_fieldcat.

ENDFORM.

*--------------------------------------------------------*
* ---- Save Button
*--------------------------------------------------------*

FORM set_pf_status USING rt_extab TYPE slis_t_extab.
  SET PF-STATUS 'ZSTANDARD'.
ENDFORM.

*--------------------------------------------------------*
* ---- Interactive
*--------------------------------------------------------*

FORM user_command USING r_ucomm  LIKE sy-ucomm
                        rs_selfield TYPE slis_selfield.

  if r_ucomm = '&IC1'.
    PERFORM handle_double_click USING rs_selfield.
  ELSEIF r_ucomm = 'BACK'.
    LEAVE TO SCREEN 0.
  ELSEIF r_ucomm = 'SAVE'.
   PERFORM save_po_data USING rs_selfield.
  ELSEIF r_ucomm = 'PRINT'.
    PERFORM print_po_pdf.
  ENDIF.


ENDFORM.