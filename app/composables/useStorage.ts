export const useStorage = () => {
    const supabase = useSupabaseClient()

    const uploadFile = async (
        bucket: string,
        path: string,
        file: File
    ): Promise<string | null> => {
        try {
            // Generate unique filename
            const fileExt = file.name.split('.').pop()
            const fileName = `${Date.now()}-${Math.random().toString(36).substring(7)}.${fileExt}`
            const filePath = `${path}/${fileName}`

            // Upload file
            const { error: uploadError } = await supabase.storage
                .from(bucket)
                .upload(filePath, file, {
                    cacheControl: '3600',
                    upsert: false
                })

            if (uploadError) throw uploadError

            // Get public URL
            const { data } = supabase.storage
                .from(bucket)
                .getPublicUrl(filePath)

            return data.publicUrl
        } catch (error) {
            console.error('Error uploading file:', error)
            return null
        }
    }

    const deleteFile = async (bucket: string, url: string): Promise<boolean> => {
        try {
            // Extract path from URL
            const urlObj = new URL(url)
            const pathMatch = urlObj.pathname.match(/\/storage\/v1\/object\/public\/[^/]+\/(.+)/)
            if (!pathMatch) return false

            const filePath = pathMatch[1]

            const { error } = await supabase.storage
                .from(bucket)
                .remove([filePath])

            if (error) throw error
            return true
        } catch (error) {
            console.error('Error deleting file:', error)
            return false
        }
    }

    return {
        uploadFile,
        deleteFile
    }
}
