"""Generate the APEX 24.2 page metadata SQL from the project page definitions."""
import sys
from pathlib import Path

HEADER = "-- Student Name: Mukunzi Prince | Student ID: 20252IMA128 | Group: B | Project: Campus Lost and Found Management System"
PAGES = {
    1: ("Overview", "OVERVIEW"),
    2: ("Search found items", "SEARCH"),
    3: ("Report an item", "REPORT"),
    4: ("Submit a claim", "CLAIM"),
    5: ("Officer desk", "OFFICER"),
    6: ("Source data", "SOURCE-DATA"),
}
CATEGORIES = "select category_name d, category_id r from prince_admin.vw_lf_categories order by 1"
LOCATIONS = "select building_name d, location_id r from prince_admin.vw_lf_locations order by 1"


def literal(value):
    return "'" + value.replace("'", "''") + "'"


def form(page, base, caption, officer_only=False):
    condition = (",p_plug_display_condition_type=>'PLSQL_EXPRESSION',"
                 "p_plug_display_when_condition=>'prince_admin.pkg_lf_apex.is_officer'") if officer_only else ""
    return (f"  wwv_flow_imp_page.create_page_plug(p_flow_id=>128,p_page_id=>{page},p_id=>{base},"
            f"p_plug_name=>{literal(caption)},p_plug_template=>l_region,"
            f"p_plug_display_sequence=>30,p_region_template_options=>'#DEFAULT#'{condition});")


def item(page, region, sequence, name, prompt, kind="NATIVE_TEXT_FIELD", lov=None, required=False, maximum=240):
    extra = "" if lov is None else (f",p_lov=>{literal(lov)},p_lov_display_null=>'YES',"
                                    "p_lov_display_extra=>'NO'")
    return (f"  wwv_flow_imp_page.create_page_item(p_flow_id=>128,p_flow_step_id=>{page},"
            f"p_id=>{region + sequence},p_item_plug_id=>{region},p_item_sequence=>{sequence},"
            f"p_name=>'P{page}_{name}',p_prompt=>{literal(prompt)},p_display_as=>{literal(kind)},"
            f"p_is_required=>{'true' if required else 'false'},p_cMaxlength=>{maximum},"
            "p_field_template=>l_label,p_item_template_options=>'#DEFAULT#'" + extra + ");")


def button(page, region, suffix, label, request):
    return (f"  wwv_flow_imp_page.create_page_button(p_flow_id=>128,p_flow_step_id=>{page},"
            f"p_id=>{region + suffix},p_button_sequence=>{suffix},p_button_plug_id=>{region},"
            f"p_button_name=>{literal(request)},p_button_image_alt=>{literal(label)},"
            "p_button_position=>'CREATE',p_button_action=>'SUBMIT',p_button_is_hot=>'Y',"
            "p_button_template_id=>l_button,p_button_template_options=>'#DEFAULT#');")


def process(page, region, suffix, caption, body, result):
    return (f"  wwv_flow_imp_page.create_page_process(p_flow_id=>128,p_flow_step_id=>{page},"
            f"p_id=>{region + suffix + 10},p_process_sequence=>{suffix},"
            f"p_process_when_button_id=>{region + suffix},p_process_name=>{literal(caption)},"
            "p_process_type=>'NATIVE_PLSQL',p_process_point=>'AFTER_SUBMIT',p_process_clob_language=>'PLSQL',"
            f"p_process_sql_clob=>{literal(body)},p_error_display_location=>'INLINE_IN_NOTIFICATION',"
            f"p_process_success_message=>{literal(result)});")


def region(page, identity, caption, expression, order):
    return (f"  wwv_flow_imp_page.create_page_plug(p_flow_id=>128,p_page_id=>{page},p_id=>{identity},"
            f"p_plug_name=>{literal(caption)},p_plug_template=>l_invisible,p_plug_display_sequence=>{order},"
            "p_plug_source_type=>'NATIVE_DYNAMIC_CONTENT',p_function_body_language=>'PLSQL',"
            f"p_plug_source=>{literal('return prince_admin.pkg_lf_apex.' + expression + ';')});")


def build(css):
    result = [HEADER, "whenever sqlerror exit failure rollback", "set define off",
              "alter session set container=b_20252ima128_prince_lf_db;",
              "alter session set current_schema=APEX_240200;",
              "declare", "  l_page number;", "  l_region number;",
              "  l_button number;", "  l_label number;", "  l_invisible number;", "begin",
              "  apex_util.set_security_group_id(apex_util.find_security_group_id('CAMPUS_LF'));",
              "  wwv_flow.g_flow_id := 128;",
              "  select default_page_template, default_region_template, default_button_template, default_label_template",
              "    into l_page,l_region,l_button,l_label from wwv_flow_themes where flow_id=128 and theme_id=42;",
              "  select id into l_invisible from wwv_flow_page_plugs where 1=0;"]
    result[-1] = ("  select coalesce(min(id),l_region) into l_invisible from wwv_flow_page_plug_templates "
                  "where flow_id=128 and lower(page_plug_template_name)='blank with attributes';")
    for page, (name, alias) in PAGES.items():
        base = 83110000 + page * 1000
        result.extend([
            f"  wwv_flow_imp_page.remove_page(p_flow_id=>128,p_page_id=>{page});",
            (f"  wwv_flow_imp_page.create_page(p_flow_id=>128,p_id=>{page},p_name=>{literal(name)},"
             f"p_alias=>'{alias}',p_step_title=>{literal(name)},p_step_template=>l_page,"
             "p_page_template_options=>'#DEFAULT#',p_allow_duplicate_submissions=>'N',"
             f"p_warn_on_unsaved_changes=>'N',p_inline_css=>{literal(css)});"),
            region(page, base+1, "Campus Lost and Found", f"render_heading({page})", 10),
        ])
        panel = base + 100
        if page == 1:
            result += [region(page, base+2, "Live campus metrics", "render_dashboard", 20)]
        elif page == 2:
            result += [
                form(page, panel, "Filter found items"),
                item(page, panel, 10, "CATEGORY", "Category", "NATIVE_SELECT_LIST", CATEGORIES),
                item(page, panel, 20, "LOCATION", "Campus location", "NATIVE_SELECT_LIST", LOCATIONS),
                item(page, panel, 30, "KEYWORD", "Keyword", maximum=100),
                button(page, panel, 90, "Search", "SEARCH"),
                region(page, base+2, "Found items", "render_search(:P2_CATEGORY,:P2_LOCATION,:P2_KEYWORD)", 40),
            ]
        elif page == 3:
            result += [
                form(page, panel, "Report details"),
                item(page, panel, 10, "TYPE", "Report type", "NATIVE_SELECT_LIST", "STATIC:Lost;LOST,Found;FOUND", True),
                item(page, panel, 20, "CATEGORY", "Category", "NATIVE_SELECT_LIST", CATEGORIES, True),
                item(page, panel, 30, "LOCATION", "Campus location", "NATIVE_SELECT_LIST", LOCATIONS, True),
                item(page, panel, 40, "SUMMARY", "General item description", "NATIVE_TEXTAREA", required=True),
                button(page, panel, 90, "Register report", "REGISTER"),
                process(page, panel, 90, "Register a campus report",
                        "declare l_id number; begin prince_admin.pkg_lf_apex.register_report(:P3_TYPE,:P3_CATEGORY,:P3_LOCATION,:P3_SUMMARY,l_id); end;",
                        "The item report was registered."),
            ]
        elif page == 4:
            result += [
                form(page, panel, "Claim details"),
                item(page, panel, 10, "REPORT_ID", "Found report number", "NATIVE_NUMBER_FIELD", required=True),
                item(page, panel, 20, "METHOD", "Verification method", "NATIVE_SELECT_LIST",
                     "STATIC:Item description;DESCRIPTION,Proof of purchase;PROOF_OF_PURCHASE,Officer check;OFFICER_CHECK", True),
                button(page, panel, 90, "Submit claim", "SUBMIT_CLAIM"),
                process(page, panel, 90, "Submit an ownership claim",
                        "declare l_id number; begin prince_admin.pkg_lf_apex.submit_claim(:P4_REPORT_ID,:P4_METHOD,l_id); end;",
                        "The claim was submitted for review."),
            ]
        elif page == 5:
            handover_panel = panel + 200
            result += [
                region(page, base+2, "Officer queue", "render_officer_queue", 20),
                form(page, panel, "Record ownership decision", officer_only=True),
                item(page, panel, 10, "CLAIM_ID", "Claim number", "NATIVE_NUMBER_FIELD"),
                item(page, panel, 20, "DECISION", "Decision", "NATIVE_SELECT_LIST", "STATIC:Approve;APPROVED,Reject;REJECTED"),
                button(page, panel, 90, "Save decision", "DECIDE"),
                process(page, panel, 90, "Save officer decision",
                        "begin prince_admin.pkg_lf_apex.review_claim(:P5_CLAIM_ID,:P5_DECISION); end;",
                        "The officer decision was saved."),
                form(page, handover_panel, "Record verified handover", officer_only=True),
                item(page, handover_panel, 10, "HANDOVER_CLAIM", "Approved claim number", "NATIVE_NUMBER_FIELD"),
                item(page, handover_panel, 20, "CODE", "Verification code (optional)", maximum=48),
                button(page, handover_panel, 90, "Confirm handover", "HANDOVER"),
                process(page, handover_panel, 90, "Record verified handover",
                        "declare l_id number; begin prince_admin.pkg_lf_apex.complete_handover(:P5_HANDOVER_CLAIM,:P5_CODE,l_id); end;",
                        "The verified handover was recorded."),
            ]
        else:
            result += [region(page, base+2, "Reference monthly volumes", "render_reference", 20)]
    return "\n".join([*result, "  commit;", "end;", "/", "show con_name", "set define on", ""])


if __name__ == "__main__":
    css = (Path(__file__).resolve().parents[1] / "apex" / "apex_style.css").read_text()
    Path(sys.argv[1]).write_text(build(css), encoding="utf-8")
