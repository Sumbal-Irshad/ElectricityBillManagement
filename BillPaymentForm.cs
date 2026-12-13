
using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows.Forms;

namespace ElectricityBillManagementGUI
{
    public partial class BillPaymentForm : Form
    {
        public BillPaymentForm()
        {
            InitializeComponent();
        }

        private void label2_Click(object sender, EventArgs e)
        {
        }

        private void textBox1_TextChanged(object sender, EventArgs e)
        {
        }

        private void txtPaymentID_TextChanged(object sender, EventArgs e)
        {
        }

        // GENERATE BILL
        private void btnGenerateBill_Click(object sender, EventArgs e)
        {
            try
            {
                string cs = System.Configuration.ConfigurationManager
                    .ConnectionStrings["DBConnection"].ConnectionString;

                using (SqlConnection con = new SqlConnection(cs))
                {
                    string query = @"INSERT INTO BILL6
                    (amount, bill_month, meter_reading, consumer_id,
                    total_units, payment_due_date, payment_status)
                    VALUES
                    (@amount, @month, @reading, @customer,
                    @units, @due, 'Unpaid')";

                    SqlCommand cmd = new SqlCommand(query, con);

                    cmd.Parameters.AddWithValue("@amount", decimal.Parse(txtAmount.Text));
                    cmd.Parameters.AddWithValue("@month", DateTime.Parse(txtBillMonth.Text));
                    cmd.Parameters.AddWithValue("@reading", decimal.Parse(txtMeterReading.Text));
                    cmd.Parameters.AddWithValue("@customer", txtCustomerID.Text);
                    cmd.Parameters.AddWithValue("@units", decimal.Parse(txtTotalUnits.Text));
                    cmd.Parameters.AddWithValue("@due", DateTime.Today.AddDays(15));

                    con.Open();
                    cmd.ExecuteNonQuery();

                    MessageBox.Show("Bill Generated Successfully!");
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        // ADD PAYMENT
        private void btnAddPayment_Click(object sender, EventArgs e)
        {
            try
            {
                string cs = System.Configuration.ConfigurationManager
                    .ConnectionStrings["DBConnection"].ConnectionString;

                using (SqlConnection con = new SqlConnection(cs))
                {
                    string query = @"INSERT INTO PAYMENT9
                    (bill_id, payment_method, Easypaisa,
                    Transaction_ID, payment_date)
                    VALUES
                    (@bill, @method, @easypaisa, @transaction, @date)";

                    SqlCommand cmd = new SqlCommand(query, con);

                    cmd.Parameters.AddWithValue("@bill", int.Parse(txtBillID.Text));
                    cmd.Parameters.AddWithValue("@method", txtPaymentMethod.Text);
                    cmd.Parameters.AddWithValue("@easypaisa", txtPaymentMethod.Text);
                    cmd.Parameters.AddWithValue("@transaction", txtTransactionID.Text);
                    cmd.Parameters.AddWithValue("@date", DateTime.Today);

                    con.Open();
                    cmd.ExecuteNonQuery();

                    MessageBox.Show("Payment Added Successfully!");
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        // VIEW BILLS
        private void btnViewBills_Click(object sender, EventArgs e)
        {
            try
            {
                string cs = System.Configuration.ConfigurationManager
                    .ConnectionStrings["DBConnection"].ConnectionString;

                using (SqlConnection con = new SqlConnection(cs))
                {
                    string query = "SELECT * FROM BILL6";

                    SqlDataAdapter da = new SqlDataAdapter(query, con);
                    DataTable dt = new DataTable();

                    da.Fill(dt);
                    dgvBills.DataSource = dt;
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        // SEARCH BILL
        private void btnSearchBill_Click(object sender, EventArgs e)
        {
            try
            {
                string cs = System.Configuration.ConfigurationManager
                    .ConnectionStrings["DBConnection"].ConnectionString;

                using (SqlConnection con = new SqlConnection(cs))
                {
                    string query = "SELECT * FROM BILL6 WHERE bill_id = @id";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@id", int.Parse(txtBillID.Text));

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();

                    da.Fill(dt);
                    dgvBills.DataSource = dt;

                    MessageBox.Show(dt.Rows.Count > 0 ?
                        "Bill Found!" : "Bill Not Found!");
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }
    }
}
