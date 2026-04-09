namespace OCD;
table 90000 "OCD Setup"
{
    DataClassification = CustomerContent;

    fields
    {
        field(10; Code; Code[20])
        {

        }
        field(20; Prefix; Code[5])
        {

        }
        field(30; Publisher; Text[100])
        {

        }
    }

    keys
    {
        key(Key1; Code)
        {
            Clustered = true;
        }
    }
}