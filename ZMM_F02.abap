*&---------------------------------------------------------------------*
*& Include ZMM_F02
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Form HANDLE_DOUBLE_CLICK
*&---------------------------------------------------------------------*

FORM handle_double_click USING p_selfield TYPE slis_selfield.

    IF p_selfield-fieldname = 'EBELN'.
      REFRESH it_item_filtered.
      LOOP AT it_item ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE ebeln = p_selfield-value .
        APPEND <fs_item> to it_item_filtered.
      ENDLOOP.

      REFRESH it_fieldcat.

      PERFORM add_column USING 'EBELN' 'PO Number'     ' ' ' ' ' '.
      PERFORM add_column USING 'EBELP' 'Item Number'   ' ' ' ' ' '.
      PERFORM add_column USING 'MATNR' 'Material No.'  ' ' ' ' ' '.
      PERFORM add_column USING 'MAKTX' 'Description'   ' ' ' ' ' '.
      PERFORM add_column USING 'MENGE' 'Quantity'      ' ' ' ' ' '.

      CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
        EXPORTING
          I_CALLBACK_PROGRAM = sy-repid
          IT_FIELDCAT        = it_fieldcat
        TABLES
          t_outtab           = it_item_filtered.

      " When Clicking Back
      PERFORM build_fieldcatalog.
    ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form HANDLE_DOUBLE_CLICK
*&---------------------------------------------------------------------*

FORM save_po_data USING p_selfield TYPE slis_selfield.
  CALL FUNCTION 'GET_GLOBALS_FROM_SLVC_FULLSCR'
      IMPORTING e_grid = ref_grid.
    IF ref_grid IS BOUND.
      ref_grid->check_changed_data( ).
    ENDIF.

    LOOP AT it_header ASSIGNING FIELD-SYMBOL(<fs_save>) WHERE chkbox = 'X'.
      CLEAR ls_ztable.
      ls_ztable-ebeln      = <fs_save>-ebeln.
      ls_ztable-lifnr      = <fs_save>-lifnr.
      ls_ztable-item_count = <fs_save>-item_count.
      ls_ztable-total_qty  = <fs_save>-total_qty.

      ls_ztable-saved_date = sy-datum.
      ls_ztable-saved_time = sy-uzeit.
      ls_ztable-saved_user = sy-uname.
      ls_ztable-zcomment   = <fs_save>-comment.

      APPEND ls_ztable TO lt_ztable.
    ENDLOOP.


    IF lt_ztable IS NOT INITIAL.
      MODIFY zmm_po_data FROM TABLE lt_ztable.
      IF sy-subrc = 0.
        COMMIT WORK.
        MESSAGE 'Saved Successful' TYPE 'S'.
      ENDIF.
    ELSE.
      MESSAGE 'Choose one row at least' TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.

    p_selfield-refresh = 'X'.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form PRINT_PO_PDF
*&---------------------------------------------------------------------*

FORM print_po_pdf.
  CALL FUNCTION 'GET_GLOBALS_FROM_SLVC_FULLSCR'
      IMPORTING e_grid = ref_grid.

    IF ref_grid IS NOT INITIAL.
      ref_grid->check_changed_data( ).
    ENDIF.

    DATA: FM_NAME         TYPE RS38l_fnam,
          fp_docparams    TYPE sfpdocparams,
          fp_outputparams TYPE sfpoutputparams,
          ls_po_data      TYPE zmm_po_data,
          lt_print_items TYPE zmm_po_item_tt.

    fp_outputparams-nodialog = 'X'.
    fp_outputparams-preview  = 'X'.

    CALL FUNCTION 'FP_JOB_OPEN'
      CHANGING
        IE_OUTPUTPARAMS = FP_OUTPUTPARAMS
      EXCEPTIONS
        OTHERS          = 5.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
      EXPORTING
        I_NAME     = 'ZMM_PO_FORM'
      IMPORTING
        E_FUNCNAME = FM_NAME.

    LOOP AT it_header ASSIGNING FIELD-SYMBOL(<fs_po>) WHERE chkbox = 'X'.
      CLEAR ls_po_data.
      ls_po_data-ebeln = <fs_po>-ebeln.
      ls_po_data-lifnr = <fs_po>-lifnr.
      ls_po_data-saved_date = sy-datum.
      ls_po_data-saved_user = sy-uname.
      ls_po_data-total_qty = <fs_po>-total_qty.
      ls_po_data-item_count = <fs_po>-item_count.


      CLEAR lt_print_items.
      LOOP AT it_item ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE ebeln = <fs_po>-ebeln.
        APPEND INITIAL LINE TO lt_print_items ASSIGNING FIELD-SYMBOL(<fs_print_item>).
        <fs_print_item>-ebelp = <fs_item>-ebelp.
        <fs_print_item>-matnr = <fs_item>-matnr.
        <fs_print_item>-maktx = <fs_item>-maktx.
        <fs_print_item>-gv_item_qty = <fs_item>-menge.
      ENDLOOP.

      CALL FUNCTION FM_NAME
        EXPORTING
          /1BCDWB/DOCPARAMS = FP_DOCPARAMS
          IS_PO_DATA        = ls_po_data
          IT_ITEMS          = lt_print_items
        EXCEPTIONS
          OTHERS            = 4.
    ENDLOOP.


    CALL FUNCTION 'FP_JOB_CLOSE'
      EXCEPTIONS
        OTHERS = 4.
ENDFORM.