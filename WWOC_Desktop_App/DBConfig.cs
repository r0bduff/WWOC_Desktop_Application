/* Class: Users.cs
 * @Authors Rob Duff, Dr.Chilton
 * 
 * Description: Due to increading pressure to add this class it has been developed.
 *              Cheers erupt through zoom call from Chiltons dining room table.
 *              
 *              UPDATE: Nvm this isnt doing anything right now it kinda broke.
 */
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace WWOC_Desktop_App
{
    class DBConfig
    {
        private static SqlConnection cnn;

        public static SqlConnection getConnection()
        {
            try
            {
                cnn = new SqlConnection(Properties.Settings.Default.GROUP4ConnectionString);
            }
            catch(Exception ex)
            {
                MessageBox.Show(ex.ToString());
            }
            return cnn;
        }
    }
}
