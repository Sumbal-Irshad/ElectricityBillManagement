
using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows.Forms;
using static System.Windows.Forms.VisualStyles.VisualStyleElement;

namespace ElectricityBillManagementGUI
{
    public partial class CustomerForm : Form
    {
        public CustomerForm()
        {
            InitializeComponent();
            TestConnection();
        }

        private void TestConnection()
        {
            string cs = System.Configuration.ConfigurationManager
                .ConnectionStrings["DBConnection"].ConnectionString;

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                MessageBox.Show("Database Connected Successfully!");
            }
        }

        private void CustomerForm_Load(object sender, EventArgs e)
        {
        }

        private void textBox5_TextChanged(object sender, EventArgs e)
        {
        }

        private void button3_Click(object sender, EventArgs e)
        {
            string cs = System.Configuration.ConfigurationManager
    .ConnectionStrings["DBConnection"].ConnectionString;

            using (SqlConnection con = new SqlConnection(cs))
            {
                string query = "DELETE FROM CUSTOMER1 WHERE cnid=@id";

                SqlCommand cmd = new SqlCommand(query, con);
                cmd.Parameters.AddWithValue("@id", txtCustomerID.Text);

                con.Open();
                int result = cmd.ExecuteNonQuery();

                MessageBox.Show(result > 0 ? "Customer Deleted Successfully!" : "Customer Not Found!");
            }
        }

        private void btnSearch_Click(object sender, EventArgs e)
        {
            string cs = System.Configuration.ConfigurationManager
    .ConnectionStrings["DBConnection"].ConnectionString;

            using (SqlConnection con = new SqlConnection(cs))
            {
                string query = "SELECT * FROM CUSTOMER1 WHERE cnid = @id";

                SqlCommand cmd = new SqlCommand(query, con);
                cmd.Parameters.AddWithValue("@id", txtCustomerID.Text);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();

                da.Fill(dt);

                dgvCustomers.DataSource = dt;

                if (dt.Rows.Count > 0)
                {
                    MessageBox.Show("Customer Found!");
                }
                else
                {
                    MessageBox.Show("Customer Not Found!");
                }
            }
        }

        private void btnAdd_Click(object sender, EventArgs e)
        {
            string cs = System.Configuration.ConfigurationManager
    .ConnectionStrings["DBConnection"].ConnectionString;

            using (SqlConnection con = new SqlConnection(cs))
            {
                string query = "INSERT INTO CUSTOMER1 (cnid, name, phone, address, gender) VALUES (@id, @name, @phone, @address, @gender)";

                SqlCommand cmd = new SqlCommand(query, con);

                cmd.Parameters.AddWithValue("@id", txtCustomerID.Text);
                cmd.Parameters.AddWithValue("@name", txtName.Text);
                cmd.Parameters.AddWithValue("@phone", txtPhone.Text);
                cmd.Parameters.AddWithValue("@address", txtAddress.Text);
                cmd.Parameters.AddWithValue("@gender", txtGender.Text);

                con.Open();
                cmd.ExecuteNonQuery();

                MessageBox.Show("Customer Added Successfully!");
            }
        }

        private void btnViewCustomers_Click(object sender, EventArgs e)
        {
            string cs = System.Configuration.ConfigurationManager
    .ConnectionStrings["DBConnection"].ConnectionString;

            using (SqlConnection con = new SqlConnection(cs))
            {
                string query = "SELECT * FROM CUSTOMER1";

                SqlDataAdapter da = new SqlDataAdapter(query, con);

                DataTable dt = new DataTable();

                da.Fill(dt);

                dgvCustomers.DataSource = dt;
            }
        }

        private void btnUpdate_Click(object sender, EventArgs e)
        {
            string cs = System.Configuration.ConfigurationManager
    .ConnectionStrings["DBConnection"].ConnectionString;

            using (SqlConnection con = new SqlConnection(cs))
            {
                string query = "UPDATE CUSTOMER1 SET name=@name, phone=@phone, address=@address, gender=@gender WHERE cnid=@id";

                SqlCommand cmd = new SqlCommand(query, con);

                cmd.Parameters.AddWithValue("@id", txtCustomerID.Text);
                cmd.Parameters.AddWithValue("@name", txtName.Text);
                cmd.Parameters.AddWithValue("@phone", txtPhone.Text);
                cmd.Parameters.AddWithValue("@address", txtAddress.Text);
                cmd.Parameters.AddWithValue("@gender", txtGender.Text);

                con.Open();
                int result = cmd.ExecuteNonQuery();

                MessageBox.Show(result > 0 ? "Customer Updated Successfully!" : "Customer Not Found!");
            }
        }
    }
}
