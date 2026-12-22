export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.1"
  }
  public: {
    Tables: {
      policies: {
        Row: {
          accidental_death_benefit: number | null
          annual_premium: number | null
          beneficiaries: string | null
          carrier: string
          cash_value: number | null
          created_at: string
          death_benefit: number | null
          document_path: string | null
          employer_name: string | null
          face_value: number | null
          id: string
          insured_name: string | null
          is_accidental_only: boolean | null
          is_employer_provided: boolean | null
          issue_date: string | null
          loan_balance: number | null
          maturity_date: string | null
          monthly_premium: number | null
          natural_death_benefit: number | null
          net_death_benefit: number | null
          notes: string | null
          payer_name: string | null
          policy_number: string | null
          policy_subtype: string | null
          policy_type: string
          primary_beneficiary: string | null
          raw_extracted_text: string | null
          riders: string[] | null
          secondary_beneficiary: string | null
          status: string | null
          updated_at: string
          user_id: string
          weekly_premium: number | null
        }
        Insert: {
          accidental_death_benefit?: number | null
          annual_premium?: number | null
          beneficiaries?: string | null
          carrier: string
          cash_value?: number | null
          created_at?: string
          death_benefit?: number | null
          document_path?: string | null
          employer_name?: string | null
          face_value?: number | null
          id?: string
          insured_name?: string | null
          is_accidental_only?: boolean | null
          is_employer_provided?: boolean | null
          issue_date?: string | null
          loan_balance?: number | null
          maturity_date?: string | null
          monthly_premium?: number | null
          natural_death_benefit?: number | null
          net_death_benefit?: number | null
          notes?: string | null
          payer_name?: string | null
          policy_number?: string | null
          policy_subtype?: string | null
          policy_type: string
          primary_beneficiary?: string | null
          raw_extracted_text?: string | null
          riders?: string[] | null
          secondary_beneficiary?: string | null
          status?: string | null
          updated_at?: string
          user_id: string
          weekly_premium?: number | null
        }
        Update: {
          accidental_death_benefit?: number | null
          annual_premium?: number | null
          beneficiaries?: string | null
          carrier?: string
          cash_value?: number | null
          created_at?: string
          death_benefit?: number | null
          document_path?: string | null
          employer_name?: string | null
          face_value?: number | null
          id?: string
          insured_name?: string | null
          is_accidental_only?: boolean | null
          is_employer_provided?: boolean | null
          issue_date?: string | null
          loan_balance?: number | null
          maturity_date?: string | null
          monthly_premium?: number | null
          natural_death_benefit?: number | null
          net_death_benefit?: number | null
          notes?: string | null
          payer_name?: string | null
          policy_number?: string | null
          policy_subtype?: string | null
          policy_type?: string
          primary_beneficiary?: string | null
          raw_extracted_text?: string | null
          riders?: string[] | null
          secondary_beneficiary?: string | null
          status?: string | null
          updated_at?: string
          user_id?: string
          weekly_premium?: number | null
        }
        Relationships: []
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      [_ in never]: never
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {},
  },
} as const
